package com.electronicstore.core.service.impl;

import com.electronicstore.core.dao.*;
import com.electronicstore.core.model.*;
import com.electronicstore.core.service.CartService;
import com.electronicstore.core.service.OrderService;
import lombok.RequiredArgsConstructor;
import lombok.extern.slf4j.Slf4j;
import org.springframework.data.domain.Page;
import org.springframework.data.domain.PageRequest;
import org.springframework.data.domain.Pageable;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

import java.math.BigDecimal;
import java.time.LocalDate;
import java.time.LocalDateTime;
import java.time.Year;
import java.util.ArrayList;
import java.util.List;
import java.util.Optional;
import java.util.Random;

/**
 * OrderServiceImpl — handles order placement, status management, and analytics.
 */
@Service("orderService")
@RequiredArgsConstructor
@Slf4j
@Transactional
public class OrderServiceImpl implements OrderService {

    private final OrderDAO orderDAO;
    private final CustomerDAO customerDAO;
    private final AddressDAO addressDAO;
    private final CartService cartService;
    private final CartDAO cartDAO;
    private final InventoryDAO inventoryDAO;
    private final CouponDAO couponDAO;

    @Override
    public OrderModel placeOrder(String email, Long addressId, String paymentMethod, String couponCode) {
        CustomerModel customer = customerDAO.findByEmail(email)
            .orElseThrow(() -> new IllegalArgumentException("Customer not found"));

        AddressModel address = addressDAO.findById(addressId)
            .orElseThrow(() -> new IllegalArgumentException("Address not found"));

        CartModel cart = cartDAO.findByCustomer(customer)
            .orElseThrow(() -> new IllegalStateException("Cart is empty"));

        if (cart.getCartEntries().isEmpty()) {
            throw new IllegalStateException("Cannot place order with empty cart");
        }

        // Build order entries from cart
        List<OrderEntryModel> orderEntries = new ArrayList<>();
        BigDecimal subtotal = BigDecimal.ZERO;

        for (CartEntryModel cartEntry : cart.getCartEntries()) {
            ProductModel product = cartEntry.getProduct();
            BigDecimal price = cartEntry.getUnitPrice();
            BigDecimal lineTotal = price.multiply(BigDecimal.valueOf(cartEntry.getQuantity()));
            subtotal = subtotal.add(lineTotal);

            OrderEntryModel entry = OrderEntryModel.builder()
                .quantity(cartEntry.getQuantity())
                .unitPrice(price)
                .totalPrice(lineTotal)
                .product(product)
                .productName(product.getName())
                .productImageUrl(product.getMainImageUrl())
                .build();
            orderEntries.add(entry);

            // Reduce stock
            inventoryDAO.findByProduct(product).ifPresent(inv -> {
                inv.setStockQuantity(Math.max(0, inv.getStockQuantity() - cartEntry.getQuantity()));
                inventoryDAO.save(inv);
            });
        }

        // Shipping
        BigDecimal shipping = subtotal.compareTo(BigDecimal.valueOf(499)) >= 0
            ? BigDecimal.ZERO : BigDecimal.valueOf(49);

        // Discount
        BigDecimal discount = cart.getDiscountAmount() != null ? cart.getDiscountAmount() : BigDecimal.ZERO;
        BigDecimal total = subtotal.subtract(discount).add(shipping);
        if (total.compareTo(BigDecimal.ZERO) < 0) total = BigDecimal.ZERO;

        // Build order
        OrderModel order = OrderModel.builder()
            .orderCode(generateOrderCode())
            .customer(customer)
            .shippingAddress(address)
            .billingAddress(address)
            .orderEntries(orderEntries)
            .orderStatus("CONFIRMED")
            .paymentStatus("COD".equals(paymentMethod) ? "PENDING" : "PAID")
            .paymentMethod(paymentMethod)
            .subtotal(subtotal)
            .discountAmount(discount)
            .shippingCharges(shipping)
            .totalAmount(total)
            .couponCode(couponCode)
            .estimatedDelivery(LocalDate.now().plusDays(5))
            .build();

        // Link entries to order
        orderEntries.forEach(e -> e.setOrder(order));

        // Update coupon usage
        if (couponCode != null && !couponCode.isBlank()) {
            couponDAO.findByCodeIgnoreCase(couponCode).ifPresent(c -> {
                c.setUsedCount(c.getUsedCount() + 1);
                couponDAO.save(c);
            });
        }

        OrderModel saved = orderDAO.save(order);

        // Clear cart
        cartService.clearCart(email);

        log.info("Order placed: {} for customer: {}", saved.getOrderCode(), email);
        return saved;
    }

    @Override
    @Transactional(readOnly = true)
    public Optional<OrderModel> getOrderByCode(String orderCode) {
        return orderDAO.findByOrderCode(orderCode);
    }

    @Override
    @Transactional(readOnly = true)
    public Page<OrderModel> getOrdersByCustomerEmail(String email, Pageable pageable) {
        return customerDAO.findByEmail(email)
            .map(c -> orderDAO.findByCustomerOrderByPlacedAtDesc(c, pageable))
            .orElse(Page.empty(pageable));
    }

    @Override
    @Transactional(readOnly = true)
    public Page<OrderModel> getAllOrders(Pageable pageable) {
        return orderDAO.findAllByOrderByPlacedAtDesc(pageable);
    }
    @Override
    @Transactional
    public OrderModel updatePaymentDetails(String orderCode, String razorpayOrderId, String razorpayPaymentId, String razorpaySignature, String paymentStatus) {
        OrderModel order = orderDAO.findByOrderCode(orderCode)
                .orElseThrow(() -> new RuntimeException("Order not found"));
        order.setRazorpayOrderId(razorpayOrderId);
        order.setRazorpayPaymentId(razorpayPaymentId);
        order.setRazorpaySignature(razorpaySignature);
        order.setPaymentStatus(paymentStatus);
        return orderDAO.save(order);
    }
    @Override
    public OrderModel updateOrderStatus(String orderCode, String newStatus) {
        OrderModel order = orderDAO.findByOrderCode(orderCode)
            .orElseThrow(() -> new IllegalArgumentException("Order not found: " + orderCode));
        order.setOrderStatus(newStatus);
        if ("DELIVERED".equals(newStatus)) {
            order.setPaymentStatus("PAID");
        }
        log.info("Order {} status changed to {}", orderCode, newStatus);
        return orderDAO.save(order);
    }

    @Override
    public OrderModel cancelOrder(String orderCode) {
        OrderModel order = orderDAO.findByOrderCode(orderCode)
            .orElseThrow(() -> new IllegalArgumentException("Order not found"));
        if (!order.isCancellable()) {
            throw new IllegalStateException("Order cannot be cancelled in status: " + order.getOrderStatus());
        }
        order.setOrderStatus("CANCELLED");
        order.setPaymentStatus("REFUNDED");
        // Restore stock
        order.getOrderEntries().forEach(entry -> {
            if (entry.getProduct() != null) {
                inventoryDAO.findByProduct(entry.getProduct()).ifPresent(inv -> {
                    inv.setStockQuantity(inv.getStockQuantity() + entry.getQuantity());
                    inventoryDAO.save(inv);
                });
            }
        });
        log.info("Order {} cancelled", orderCode);
        return orderDAO.save(order);
    }

    @Override
    public String generateOrderCode() {
        int year = Year.now().getValue();
        int random = new Random().nextInt(900000) + 100000;
        return "ES-" + year + random;
    }

    @Override
    @Transactional(readOnly = true)
    public BigDecimal getTotalRevenue() {
        BigDecimal rev = orderDAO.sumTotalRevenue();
        return rev != null ? rev : BigDecimal.ZERO;
    }

    @Override
    @Transactional(readOnly = true)
    public BigDecimal getTodayRevenue() {
        BigDecimal rev = orderDAO.sumRevenueAfter(LocalDateTime.now().withHour(0).withMinute(0).withSecond(0));
        return rev != null ? rev : BigDecimal.ZERO;
    }

    @Override
    @Transactional(readOnly = true)
    public long getOrderCountByStatus(String status) {
        return orderDAO.countByOrderStatus(status);
    }

    @Override
    @Transactional(readOnly = true)
    public long getTotalOrderCount() {
        return orderDAO.count();
    }

    @Override
    @Transactional(readOnly = true)
    public List<OrderModel> getRecentOrders(int limit) {
        return orderDAO.findRecentOrders(PageRequest.of(0, limit));
    }
}
