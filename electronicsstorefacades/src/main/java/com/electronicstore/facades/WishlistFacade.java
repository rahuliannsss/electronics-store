package com.electronicstore.facades;

import com.electronicstore.core.model.WishlistModel;
import com.electronicstore.core.service.WishlistService;
import com.electronicstore.facades.dto.ProductData;
import lombok.RequiredArgsConstructor;
import org.springframework.stereotype.Component;

import java.util.List;
import java.util.stream.Collectors;

/**
 * WishlistFacade — wishlist operations exposing ProductData DTOs.
 */
@Component
@RequiredArgsConstructor
public class WishlistFacade {

    private final WishlistService wishlistService;
    private final ProductFacade productFacade;

    public List<ProductData> getWishlistProducts(String email) {
        return wishlistService.getWishlistByCustomer(email).stream()
                .filter(w -> w.getProduct() != null)
                .map(w -> productFacade.convert(w.getProduct(), email))
                .collect(Collectors.toList());
    }

    public void addToWishlist(String email, Long productId) {
        wishlistService.addToWishlist(email, productId);
    }

    public void removeFromWishlist(String email, Long productId) {
        wishlistService.removeFromWishlist(email, productId);
    }

    public boolean isInWishlist(String email, Long productId) {
        return wishlistService.isInWishlist(email, productId);
    }

    public void moveToCart(String email, Long productId) {
        wishlistService.moveToCart(email, productId);
    }

    public long getWishlistCount(String email) {
        return wishlistService.getWishlistCount(email);
    }
}
