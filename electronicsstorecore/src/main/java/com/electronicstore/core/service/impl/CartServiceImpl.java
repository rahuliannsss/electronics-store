package com.electronicstore.core.service.impl;

import com.electronicstore.core.dao.*;
import com.electronicstore.core.model.*;
import com.electronicstore.core.service.CartService;
import lombok.RequiredArgsConstructor;
import lombok.extern.slf4j.Slf4j;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

import java.math.BigDecimal;
import java.util.Optional;

/**
 * CartServiceImpl — manages cart operations for both authenticated and guest users.
 */
@Service("cartService")
@RequiredArgsConstructor
@Slf4j
@Transactional
public class CartServiceImpl implements CartService {

    private final CartDAO cartDAO;
    private final CustomerDAO customerDAO;
    private final ProductDAO productDAO;
    private final InventoryDAO inventoryDAO;
    private final CouponDAO couponDAO;

    @Override
    public CartModel getOrCreateCartByEmail(String email) {
        CustomerModel customer = customerDAO.findByEmail(email)
            .orElseThrow(() -> new IllegalArgumentException("Customer not found: " + email));
        return cartDAO.findByCustomer(customer).orElseGet(() -> {
            CartModel newCart = CartModel.builder().customer(customer).build();
            return cartDAO.save(newCart);
        });
    }

    @Override
    public CartModel getOrCreateCartBySession(String sessionId) {
        return cartDAO.findBySessionId(sessionId).orElseGet(() -> {
            CartModel newCart = CartModel.builder().sessionId(sessionId).build();
            return cartDAO.save(newCart);
        });
    }

    @Override
    public CartModel addToCart(String email, Long productId, int quantity) {
        CartModel cart = getOrCreateCartByEmail(email);
        ProductModel product = productDAO.findById(productId)
            .orElseThrow(() -> new IllegalArgumentException("Product not found: " + productId));

        // Check inventory
        InventoryModel inventory = inventoryDAO.findByProduct(product).orElse(null);
        if (inventory == null || inventory.getAvailableQuantity() < quantity) {
            throw new IllegalStateException("Insufficient stock for product: " + product.getName());
        }

        // Check if product already in cart — increase quantity
        Optional<CartEntryModel> existing = cart.getCartEntries().stream()
            .filter(e -> e.getProduct().getId().equals(productId))
            .findFirst();

        if (existing.isPresent()) {
            CartEntryModel entry = existing.get();
            int newQty = entry.getQuantity() + quantity;
            if (newQty > 10) newQty = 10; // max 10 per item
            entry.setQuantity(newQty);
        } else {
            BigDecimal price = product.getSalePrice() != null ? product.getSalePrice() : product.getRegularPrice();
            CartEntryModel entry = CartEntryModel.builder()
                .cart(cart)
                .product(product)
                .quantity(quantity)
                .unitPrice(price)
                .build();
            cart.getCartEntries().add(entry);
        }

        log.info("Added product {} to cart for {}", productId, email);
        return cartDAO.save(cart);
    }

    @Override
    public CartModel updateCartItemQuantity(String email, Long entryId, int quantity) {
        CartModel cart = getOrCreateCartByEmail(email);
        cart.getCartEntries().stream()
            .filter(e -> e.getId().equals(entryId))
            .findFirst()
            .ifPresent(e -> {
                if (quantity <= 0) {
                    cart.getCartEntries().remove(e);
                } else {
                    e.setQuantity(Math.min(quantity, 10));
                }
            });
        return cartDAO.save(cart);
    }

    @Override
    public CartModel removeFromCart(String email, Long entryId) {
        CartModel cart = getOrCreateCartByEmail(email);
        cart.getCartEntries().removeIf(e -> e.getId().equals(entryId));
        return cartDAO.save(cart);
    }

    @Override
    public void clearCart(String email) {
        CustomerModel customer = customerDAO.findByEmail(email)
            .orElseThrow(() -> new IllegalArgumentException("Customer not found"));
        cartDAO.findByCustomer(customer).ifPresent(cart -> {
            cart.getCartEntries().clear();
            cart.setCouponCode(null);
            cart.setDiscountAmount(BigDecimal.ZERO);
            cartDAO.save(cart);
        });
    }

    @Override
    public CartModel applyCoupon(String email, String couponCode) {
        CartModel cart = getOrCreateCartByEmail(email);
        CouponModel coupon = couponDAO.findByCodeIgnoreCase(couponCode)
            .orElseThrow(() -> new IllegalArgumentException("Invalid coupon code"));

        if (!coupon.isCurrentlyValid()) {
            throw new IllegalStateException("Coupon has expired or reached usage limit");
        }

        BigDecimal subtotal = calculateSubtotal(cart);
        if (subtotal.compareTo(coupon.getMinimumOrderValue()) < 0) {
            throw new IllegalStateException("Minimum order value of ₹" + coupon.getMinimumOrderValue() + " required");
        }

        BigDecimal discount;
        if ("PERCENTAGE".equals(coupon.getDiscountType())) {
            discount = subtotal.multiply(coupon.getDiscountValue()).divide(BigDecimal.valueOf(100));
            if (coupon.getMaximumDiscount() != null && discount.compareTo(coupon.getMaximumDiscount()) > 0) {
                discount = coupon.getMaximumDiscount();
            }
        } else {
            discount = coupon.getDiscountValue();
        }

        cart.setCouponCode(couponCode.toUpperCase());
        cart.setDiscountAmount(discount);
        log.info("Applied coupon {} to cart for {}", couponCode, email);
        return cartDAO.save(cart);
    }

    @Override
    public CartModel removeCoupon(String email) {
        CartModel cart = getOrCreateCartByEmail(email);
        cart.setCouponCode(null);
        cart.setDiscountAmount(BigDecimal.ZERO);
        return cartDAO.save(cart);
    }

    @Override
    @Transactional(readOnly = true)
    public int getCartItemCount(String email) {
        try {
            CustomerModel customer = customerDAO.findByEmail(email).orElse(null);
            if (customer == null) return 0;
            return cartDAO.findByCustomer(customer)
                .map(cart -> cart.getCartEntries().stream().mapToInt(CartEntryModel::getQuantity).sum())
                .orElse(0);
        } catch (Exception e) {
            return 0;
        }
    }

    @Override
    @Transactional(readOnly = true)
    public BigDecimal calculateSubtotal(CartModel cart) {
        return cart.getCartEntries().stream()
            .map(CartEntryModel::getTotalPrice)
            .reduce(BigDecimal.ZERO, BigDecimal::add);
    }

    @Override
    public void mergeGuestCartToUser(String sessionId, String email) {
        cartDAO.findBySessionId(sessionId).ifPresent(guestCart -> {
            CartModel userCart = getOrCreateCartByEmail(email);
            guestCart.getCartEntries().forEach(entry -> {
                boolean exists = userCart.getCartEntries().stream()
                    .anyMatch(e -> e.getProduct().getId().equals(entry.getProduct().getId()));
                if (!exists) {
                    CartEntryModel newEntry = CartEntryModel.builder()
                        .cart(userCart)
                        .product(entry.getProduct())
                        .quantity(entry.getQuantity())
                        .unitPrice(entry.getUnitPrice())
                        .build();
                    userCart.getCartEntries().add(newEntry);
                }
            });
            cartDAO.save(userCart);
            cartDAO.delete(guestCart);
            log.info("Merged guest cart {} to user {}", sessionId, email);
        });
    }
}
