package com.electronicstore.core.service;

import com.electronicstore.core.model.CartModel;
import java.math.BigDecimal;

/** CartService — shopping cart operations. */
public interface CartService {
    CartModel getOrCreateCartByEmail(String email);
    CartModel getOrCreateCartBySession(String sessionId);
    CartModel addToCart(String email, Long productId, int quantity);
    CartModel updateCartItemQuantity(String email, Long entryId, int quantity);
    CartModel removeFromCart(String email, Long entryId);
    void clearCart(String email);
    CartModel applyCoupon(String email, String couponCode);
    CartModel removeCoupon(String email);
    int getCartItemCount(String email);
    BigDecimal calculateSubtotal(CartModel cart);
    void mergeGuestCartToUser(String sessionId, String email);
}
