package com.electronicstore.web.controller;

import com.electronicstore.facades.CartFacade;
import com.electronicstore.facades.WishlistFacade;
import com.electronicstore.facades.dto.CartData;
import com.electronicstore.facades.dto.ProductData;
import lombok.extern.slf4j.Slf4j;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.security.access.prepost.PreAuthorize;
import org.springframework.security.core.Authentication;
import org.springframework.stereotype.Controller;
import org.springframework.ui.Model;
import org.springframework.web.bind.annotation.GetMapping;
import org.springframework.web.bind.annotation.PostMapping;
import org.springframework.web.bind.annotation.RequestParam;
import org.springframework.web.bind.annotation.ResponseBody;

import java.util.HashMap;
import java.util.List;
import java.util.Map;

/**
 * WishlistController — handles all wishlist interactions.
 * Delegates to WishlistFacade and CartFacade.
 */
@Slf4j
@Controller
public class WishlistController {

    @Autowired
    private WishlistFacade wishlistFacade;

    @Autowired
    private CartFacade cartFacade;

    // ── View ──────────────────────────────────────────────────────────────────

    @GetMapping("/wishlist")
    @PreAuthorize("isAuthenticated()")
    public String viewWishlist(final Model model, final Authentication auth) {
        final String email = auth.getName();
        log.debug("Fetching wishlist for user [{}]", email);
        try {
            List<ProductData> wishlistProducts = wishlistFacade.getWishlistProducts(email);
            model.addAttribute("wishlistProducts", wishlistProducts);
            model.addAttribute("wishlistCount", wishlistProducts.size());
        } catch (Exception ex) {
            log.error("Error fetching wishlist for user [{}]: {}", email, ex.getMessage(), ex);
            model.addAttribute("wishlistProducts", List.of());
            model.addAttribute("wishlistCount", 0);
            model.addAttribute("errorMessage", "Unable to load wishlist. Please try again later.");
        }
        return "wishlist/wishlist";
    }

    // ── AJAX Endpoints ────────────────────────────────────────────────────────

    @PostMapping("/wishlist/add")
    @ResponseBody
    @PreAuthorize("isAuthenticated()")
    public Map<String, Object> addToWishlist(
            @RequestParam("productId") final Long productId,
            final Authentication auth) {
        final String email = auth.getName();
        final Map<String, Object> response = new HashMap<>();
        try {
            wishlistFacade.addToWishlist(email, productId);
            response.put("success", true);
            response.put("message", "Product added to wishlist.");
            response.put("wishlistCount", (int) wishlistFacade.getWishlistCount(email));
        } catch (Exception ex) {
            log.error("Failed to add product [{}] to wishlist for [{}]: {}", productId, email, ex.getMessage());
            response.put("success", false);
            response.put("message", "Failed to add product to wishlist.");
            response.put("wishlistCount", 0);
        }
        return response;
    }

    @PostMapping("/wishlist/remove")
    @ResponseBody
    @PreAuthorize("isAuthenticated()")
    public Map<String, Object> removeFromWishlist(
            @RequestParam("productId") final Long productId,
            final Authentication auth) {
        final String email = auth.getName();
        final Map<String, Object> response = new HashMap<>();
        try {
            wishlistFacade.removeFromWishlist(email, productId);
            response.put("success", true);
            response.put("message", "Product removed from wishlist.");
            response.put("wishlistCount", (int) wishlistFacade.getWishlistCount(email));
        } catch (Exception ex) {
            log.error("Failed to remove product [{}] from wishlist for [{}]: {}", productId, email, ex.getMessage());
            response.put("success", false);
            response.put("message", "Failed to remove product from wishlist.");
            response.put("wishlistCount", 0);
        }
        return response;
    }

    @PostMapping("/wishlist/move-to-cart")
    @ResponseBody
    @PreAuthorize("isAuthenticated()")
    public Map<String, Object> moveToCart(
            @RequestParam("productId") final Long productId,
            @RequestParam(value = "quantity", defaultValue = "1") final int quantity,
            final Authentication auth) {
        final String email = auth.getName();
        final Map<String, Object> response = new HashMap<>();
        try {
            wishlistFacade.removeFromWishlist(email, productId);
            CartData cartData = cartFacade.addToCart(email, true, productId, quantity);
            response.put("success", true);
            response.put("message", "Product moved to cart.");
            response.put("cartCount", cartData.getTotalItems());
            response.put("wishlistCount", (int) wishlistFacade.getWishlistCount(email));
        } catch (Exception ex) {
            log.error("Failed to move product [{}] to cart for [{}]: {}", productId, email, ex.getMessage());
            response.put("success", false);
            response.put("message", "Failed to move product to cart.");
            response.put("cartCount", 0);
            response.put("wishlistCount", 0);
        }
        return response;
    }
}
