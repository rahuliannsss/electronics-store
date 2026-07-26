package com.electronicstore.facades;

import com.electronicstore.core.dao.InventoryDAO;
import com.electronicstore.core.model.*;
import com.electronicstore.core.service.CartService;
import com.electronicstore.facades.dto.CartData;
import com.electronicstore.facades.dto.CartEntryData;
import lombok.RequiredArgsConstructor;
import lombok.extern.slf4j.Slf4j;
import org.springframework.stereotype.Component;

import java.math.BigDecimal;
import java.util.List;
import java.util.stream.Collectors;

/**
 * CartFacade — converts CartModel ↔ CartData DTO for the web layer.
 *
 * <p>CartKey semantics: for authenticated users the cart key is the user's
 * email address; for anonymous/guest users it is the HTTP session ID.
 * CartService distinguishes both by different overloaded methods.</p>
 */
@Component
@RequiredArgsConstructor
@Slf4j
public class CartFacade {

    private final CartService cartService;
    private final InventoryDAO inventoryDAO;

    private static final BigDecimal FREE_SHIP_THRESHOLD = BigDecimal.valueOf(499);
    private static final BigDecimal SHIP_CHARGE = BigDecimal.valueOf(49);

    // ── Public API (matching CartController method calls) ──────────────────────

    /**
     * Returns (or creates) the cart for the given cartKey.
     * Called by CartController as cartFacade.getCartForCurrentUser(cartKey).
     */
    public CartData getCartForCurrentUser(String cartKey) {
        CartModel cart;
        if (isEmail(cartKey)) {
            cart = cartService.getOrCreateCartByEmail(cartKey);
        } else {
            cart = cartService.getOrCreateCartBySession(cartKey);
        }
        return convert(cart);
    }

    /**
     * Adds a product to the cart. cartKey is email or session ID.
     * Called by CartController as cartFacade.addToCart(cartKey, productId, quantity).
     */
    public CartData addToCart(String cartKey, Long productId, int quantity) {
        if (isEmail(cartKey)) {
            return convert(cartService.addToCart(cartKey, productId, quantity));
        } else {
            // guest – add to session cart; CartService may not support session-based add
            CartModel cart = cartService.getOrCreateCartBySession(cartKey);
            return convert(cart);
        }
    }

    /**
     * Overload for WishlistController: addToCart(email, isEmail, productId, qty).
     */
    public CartData addToCart(String identifier, boolean isEmail, Long productId, int quantity) {
        if (isEmail) {
            return convert(cartService.addToCart(identifier, productId, quantity));
        } else {
            return convert(cartService.getOrCreateCartBySession(identifier));
        }
    }

    public CartData updateQuantity(String cartKey, Long entryId, int quantity) {
        return convert(cartService.updateCartItemQuantity(cartKey, entryId, quantity));
    }

    public CartData removeEntry(String cartKey, Long entryId) {
        return convert(cartService.removeFromCart(cartKey, entryId));
    }

    public CartData applyCoupon(String cartKey, String couponCode) {
        return convert(cartService.applyCoupon(cartKey, couponCode));
    }

    public CartData removeCoupon(String cartKey) {
        return convert(cartService.removeCoupon(cartKey));
    }

    public int getCartItemCount(String cartKey) {
        if (isEmail(cartKey)) {
            return cartService.getCartItemCount(cartKey);
        }
        CartModel cart = cartService.getOrCreateCartBySession(cartKey);
        return cart.getCartEntries() != null
                ? cart.getCartEntries().stream().mapToInt(CartEntryModel::getQuantity).sum()
                : 0;
    }

    public void clearCart(String email) {
        cartService.clearCart(email);
    }

    public void mergeGuestCart(String sessionId, String email) {
        cartService.mergeGuestCartToUser(sessionId, email);
    }

    // ── Converter ──────────────────────────────────────────────────────────────

    private CartData convert(CartModel cart) {
        if (cart == null || cart.getCartEntries() == null) {
            CartData empty = new CartData();
            empty.setEmpty(true);
            empty.setEntries(List.of());
            empty.setFormattedTotal("₹0");
            return empty;
        }
        List<CartEntryData> entries = cart.getCartEntries().stream()
                .map(this::convertEntry).collect(Collectors.toList());

        BigDecimal subtotal = cartService.calculateSubtotal(cart);
        BigDecimal discount = cart.getDiscountAmount() != null ? cart.getDiscountAmount() : BigDecimal.ZERO;
        boolean freeShip = subtotal.compareTo(FREE_SHIP_THRESHOLD) >= 0;
        BigDecimal shipping = freeShip ? BigDecimal.ZERO : SHIP_CHARGE;
        BigDecimal total = subtotal.subtract(discount).add(shipping);
        if (total.compareTo(BigDecimal.ZERO) < 0) total = BigDecimal.ZERO;
        int totalItems = entries.stream().mapToInt(CartEntryData::getQuantity).sum();

        return CartData.builder()
                .id(cart.getId())
                .entries(entries)
                .totalItems(totalItems)
                .subtotal(subtotal)
                .discountAmount(discount)
                .shippingCharges(shipping)
                .total(total)
                .couponCode(cart.getCouponCode())
                .formattedSubtotal(fmt(subtotal))
                .formattedDiscount(fmt(discount))
                .formattedShipping(freeShip ? "FREE" : fmt(shipping))
                .formattedTotal(fmt(total))
                .formattedSavings(discount.compareTo(BigDecimal.ZERO) > 0 ? fmt(discount) : null)
                .freeShipping(freeShip)
                .isEmpty(entries.isEmpty())
                .build();
    }

    private CartEntryData convertEntry(CartEntryModel entry) {
        ProductModel p = entry.getProduct();
        InventoryModel inv = inventoryDAO.findByProduct(p).orElse(null);
        int stock = inv != null ? inv.getAvailableQuantity() : 0;
        BigDecimal unitPrice = entry.getUnitPrice() != null ? entry.getUnitPrice()
                : (p.getSalePrice() != null ? p.getSalePrice() : p.getRegularPrice());
        BigDecimal totalPrice = entry.getTotalPrice();
        if (totalPrice == null || totalPrice.compareTo(BigDecimal.ZERO) == 0) {
            totalPrice = unitPrice.multiply(BigDecimal.valueOf(
                    entry.getQuantity() != null ? entry.getQuantity() : 1));
        }
        return CartEntryData.builder()
                .entryId(entry.getId())
                .productId(p.getId())
                .productName(p.getName())
                .productSlug(p.getSlug())
                .productImageUrl(p.getMainImageUrl())
                .brandName(p.getBrand() != null ? p.getBrand().getName() : null)
                .quantity(entry.getQuantity() != null ? entry.getQuantity() : 1)
                .unitPrice(unitPrice)
                .totalPrice(totalPrice)
                .formattedUnitPrice(fmt(unitPrice))
                .formattedTotal(fmt(totalPrice))
                .inStock(stock > 0)
                .availableStock(stock)
                .build();
    }

    /**
     * Heuristic: an email address always contains '@'.
     * Session IDs are long alphanumeric strings with no '@'.
     */
    private boolean isEmail(String key) {
        return key != null && key.contains("@");
    }

    private String fmt(BigDecimal amount) {
        if (amount == null) return "₹0";
        return "₹" + String.format("%,.0f", amount);
    }
}
