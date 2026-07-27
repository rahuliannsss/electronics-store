package com.electronicstore.facades;

import com.electronicstore.core.model.*;
import com.electronicstore.core.service.OrderService;
import com.electronicstore.facades.dto.AddressData;
import com.electronicstore.facades.dto.OrderData;
import com.electronicstore.facades.dto.OrderEntryData;
import lombok.RequiredArgsConstructor;
import org.springframework.data.domain.Page;
import org.springframework.data.domain.Pageable;
import org.springframework.stereotype.Component;

import java.math.BigDecimal;
import java.time.format.DateTimeFormatter;
import java.util.List;
import java.util.Optional;
import java.util.stream.Collectors;

/**
 * OrderFacade — converts OrderModel ↔ OrderData DTO.
 */
@Component
@RequiredArgsConstructor
public class OrderFacade {

    private final OrderService orderService;

    private static final DateTimeFormatter DTF = DateTimeFormatter.ofPattern("dd MMM yyyy, HH:mm");
    private static final DateTimeFormatter DF  = DateTimeFormatter.ofPattern("dd MMM yyyy");

    public OrderData placeOrder(String email, Long addressId, String paymentMethod, String couponCode) {
        return convert(orderService.placeOrder(email, addressId, paymentMethod, couponCode));
    }

    public Optional<OrderData> getOrderByCode(String orderCode) {
        return orderService.getOrderByCode(orderCode).map(this::convert);
    }

    public Page<OrderData> getOrdersForCustomer(String email, Pageable pageable) {
        return orderService.getOrdersByCustomerEmail(email, pageable).map(this::convert);
    }

    public Page<OrderData> getAllOrders(Pageable pageable) {
        return orderService.getAllOrders(pageable).map(this::convert);
    }

    public OrderData updateOrderStatus(String orderCode, String status) {
        return convert(orderService.updateOrderStatus(orderCode, status));
    }

    public OrderData cancelOrder(String orderCode) {
        return convert(orderService.cancelOrder(orderCode));
    }

    public OrderData updatePaymentDetails(String orderCode, String rzpOrderId, String rzpPaymentId, String rzpSignature, String status) {
        return convert(orderService.updatePaymentDetails(orderCode, rzpOrderId, rzpPaymentId, rzpSignature, status));
    }

    public List<OrderData> getRecentOrders(int limit) {
        return orderService.getRecentOrders(limit).stream().map(this::convert).collect(Collectors.toList());
    }

    public BigDecimal getTotalRevenue() { return orderService.getTotalRevenue(); }

    public OrderData getOrderDetails(String orderCode) {
        return orderService.getOrderByCode(orderCode).map(this::convert).orElse(null);
    }
    public BigDecimal getTodayRevenue() { return orderService.getTodayRevenue(); }
    public long getTotalOrderCount()   { return orderService.getTotalOrderCount(); }
    public long getPendingOrderCount() { return orderService.getOrderCountByStatus("PENDING"); }
    public long getOrderCountByStatus(String s) { return orderService.getOrderCountByStatus(s); }

    /**
     * Returns a summary map for the admin dashboard.
     * Keys: totalRevenue, todayRevenue, totalOrders, pendingOrders, recentOrders.
     */
    public java.util.Map<String, Object> getDashboardData() {
        java.util.Map<String, Object> map = new java.util.LinkedHashMap<>();
        map.put("totalRevenue",   orderService.getTotalRevenue());
        map.put("todayRevenue",   orderService.getTodayRevenue());
        map.put("totalOrders",    orderService.getTotalOrderCount());
        map.put("pendingOrders",  orderService.getOrderCountByStatus("PENDING"));
        map.put("recentOrders",   orderService.getRecentOrders(10).stream()
                .map(this::convert).toList());
        return map;
    }

    // ── Converter ──────────────────────────────────────────────────────────────

    public OrderData convert(OrderModel order) {
        if (order == null) return null;

        List<OrderEntryData> entries = order.getOrderEntries().stream().map(e -> OrderEntryData.builder()
                .id(e.getId())
                .productId(e.getProduct() != null ? e.getProduct().getId() : null)
                .productName(e.getProductName())
                .productImageUrl(e.getProductImageUrl())
                .productSlug(e.getProduct() != null ? e.getProduct().getSlug() : null)
                .quantity(e.getQuantity())
                .unitPrice(e.getUnitPrice())
                .totalPrice(e.getTotalPrice())
                .formattedUnitPrice(fmt(e.getUnitPrice()))
                .formattedTotal(fmt(e.getTotalPrice()))
                .build()).collect(Collectors.toList());

        AddressData addr = null;
        if (order.getShippingAddress() != null) {
            AddressModel a = order.getShippingAddress();
            addr = AddressData.builder()
                    .id(a.getId()).fullName(a.getFullName()).phone(a.getPhone())
                    .addressLine1(a.getAddressLine1()).addressLine2(a.getAddressLine2())
                    .city(a.getCity()).state(a.getState()).pincode(a.getPincode())
                    .country(a.getCountry()).addressType(a.getAddressType())
                    .formattedAddress(a.getFormattedAddress())
                    .build();
        }

        return OrderData.builder()
                .id(order.getId())
                .orderCode(order.getOrderCode())
                .customerName(order.getCustomer() != null ? order.getCustomer().getFullName() : null)
                .customerEmail(order.getCustomer() != null ? order.getCustomer().getEmail() : null)
                .entries(entries)
                .orderStatus(order.getOrderStatus())
                .orderStatusLabel(statusLabel(order.getOrderStatus()))
                .paymentStatus(order.getPaymentStatus())
                .paymentMethod(order.getPaymentMethod())
                .paymentMethodLabel(paymentLabel(order.getPaymentMethod()))
                .subtotal(order.getSubtotal())
                .discountAmount(order.getDiscountAmount())
                .shippingCharges(order.getShippingCharges())
                .totalAmount(order.getTotalAmount())
                .formattedTotal(fmt(order.getTotalAmount()))
                .couponCode(order.getCouponCode())
                .trackingNumber(order.getTrackingNumber())
                .estimatedDelivery(order.getEstimatedDelivery() != null
                        ? order.getEstimatedDelivery().format(DF) : null)
                .placedAt(order.getPlacedAt() != null ? order.getPlacedAt().format(DTF) : null)
                .shippingAddress(addr)
                .cancellable(order.isCancellable())
                .razorpayOrderId(order.getRazorpayOrderId())
                .razorpayPaymentId(order.getRazorpayPaymentId())
                .razorpaySignature(order.getRazorpaySignature())
                .build();
    }

    private String statusLabel(String s) {
        if (s == null) return "Unknown";
        return switch (s) {
            case "PENDING"    -> "Order Placed";
            case "CONFIRMED"  -> "Confirmed";
            case "PROCESSING" -> "Processing";
            case "SHIPPED"    -> "Shipped";
            case "DELIVERED"  -> "Delivered";
            case "CANCELLED"  -> "Cancelled";
            case "RETURNED"   -> "Returned";
            default -> s;
        };
    }

    private String paymentLabel(String m) {
        if (m == null) return "N/A";
        return switch (m) {
            case "COD"         -> "Cash on Delivery";
            case "CREDIT_CARD" -> "Credit Card";
            case "DEBIT_CARD"  -> "Debit Card";
            case "UPI"         -> "UPI";
            case "NET_BANKING" -> "Net Banking";
            default -> m;
        };
    }

    private String fmt(BigDecimal amount) {
        if (amount == null) return "₹0";
        return "₹" + String.format("%,.0f", amount);
    }
}
