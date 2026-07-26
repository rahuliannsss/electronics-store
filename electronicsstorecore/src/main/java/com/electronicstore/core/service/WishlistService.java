package com.electronicstore.core.service;

import com.electronicstore.core.model.WishlistModel;
import java.util.List;

/** WishlistService — wishlist management operations. */
public interface WishlistService {
    List<WishlistModel> getWishlistByCustomer(String email);
    WishlistModel addToWishlist(String email, Long productId);
    void removeFromWishlist(String email, Long productId);
    boolean isInWishlist(String email, Long productId);
    void moveToCart(String email, Long productId);
    long getWishlistCount(String email);
}
