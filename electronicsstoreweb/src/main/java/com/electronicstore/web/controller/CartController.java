package com.electronicstore.web.controller;

import com.electronicstore.facades.CartFacade;
import com.electronicstore.facades.dto.CartData;
import jakarta.servlet.http.HttpSession;
import lombok.extern.slf4j.Slf4j;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.http.MediaType;
import org.springframework.security.core.Authentication;
import org.springframework.stereotype.Controller;
import org.springframework.ui.Model;
import org.springframework.web.bind.annotation.GetMapping;
import org.springframework.web.bind.annotation.PostMapping;
import org.springframework.web.bind.annotation.RequestMapping;
import org.springframework.web.bind.annotation.RequestParam;
import org.springframework.web.bind.annotation.ResponseBody;

import java.math.BigDecimal;
import java.util.HashMap;
import java.util.Map;

/**
 * Spring MVC controller handling all shopping-cart interactions.
 *
 * <p>Supports both authenticated users and anonymous guests:</p>
 * <ul>
 *   <li>Authenticated users are identified by their principal name (email / username).
 *       Their cart persists across sessions.</li>
 *   <li>Anonymous users are identified by the HTTP session ID. Their cart lives only
 *       for the duration of the session and is typically merged on login.</li>
 * </ul>
 *
 * <p>AJAX endpoints ({@link ResponseBody}) return a plain {@link Map} serialised to
 * JSON. The caller can inspect the {@code success} boolean to distinguish between
 * successful and error responses.</p>
 *
 * @author Electronics Store Team
 * @since 1.0
 */
@Controller
@RequestMapping
@Slf4j
public class CartController {

    @Autowired
    private CartFacade cartFacade;

    // ─────────────────────────────────────────────────────────────────────────
    // View endpoint
    // ─────────────────────────────────────────────────────────────────────────

    /**
     * Renders the shopping-cart page.
     *
     * <p>Model attributes added:</p>
     * <ul>
     *   <li>{@code cart} – the {@link CartData} for the current user / session</li>
     * </ul>
     *
     * @param model          Spring MVC model
     * @param authentication current Spring Security authentication (may be {@code null})
     * @param session        current HTTP session
     * @return logical view name {@code "cart/cart"}
     */
    @GetMapping("/cart")
    public String viewCart(
            Model model,
            Authentication authentication,
            HttpSession session) {

        String cartKey = getCartKey(authentication, session);
        log.info("Viewing cart for key='{}'", cartKey);

        CartData cart;
        try {
            cart = cartFacade.getCartForCurrentUser(cartKey);
        } catch (Exception e) {
            log.error("Error loading cart for key='{}': {}", cartKey, e.getMessage(), e);
            cart = new CartData();   // render an empty cart instead of a 500
        }

        model.addAttribute("cart", cart);
        return "cart/cart";
    }

    // ─────────────────────────────────────────────────────────────────────────
    // AJAX – cart mutation endpoints
    // ─────────────────────────────────────────────────────────────────────────

    /**
     * Adds a product to the cart.
     *
     * <p>Returns a JSON object with:</p>
     * <ul>
     *   <li>{@code success}   – {@code true} on success</li>
     *   <li>{@code message}   – human-readable status message</li>
     *   <li>{@code cartCount} – updated total item count in the cart</li>
     * </ul>
     *
     * @param productId      the product to add
     * @param quantity       number of units to add (default {@code 1})
     * @param authentication current Spring Security authentication (may be {@code null})
     * @param session        current HTTP session
     * @return JSON response map
     */
    @PostMapping(value = "/cart/add", produces = MediaType.APPLICATION_JSON_VALUE)
    @ResponseBody
    public Map<String, Object> addToCart(
            @RequestParam Long productId,
            @RequestParam(defaultValue = "1") int quantity,
            Authentication authentication,
            HttpSession session) {

        String cartKey = getCartKey(authentication, session);
        log.info("Adding productId={} qty={} to cart key='{}'", productId, quantity, cartKey);

        Map<String, Object> response = new HashMap<>();
        try {
            cartFacade.addToCart(cartKey, productId, quantity);
            int count = cartFacade.getCartItemCount(cartKey);
            response.put("success",   true);
            response.put("message",   "Added to cart");
            response.put("cartCount", count);
        } catch (Exception e) {
            log.error("Failed to add productId={} to cart key='{}': {}",
                    productId, cartKey, e.getMessage(), e);
            response.put("success", false);
            response.put("message", "Failed to add product to cart: " + e.getMessage());
        }
        return response;
    }

    /**
     * Updates the quantity of an existing cart entry.
     *
     * <p>Returns a JSON object with:</p>
     * <ul>
     *   <li>{@code success}   – {@code true} on success</li>
     *   <li>{@code message}   – human-readable status message</li>
     *   <li>{@code cartCount} – updated total item count in the cart</li>
     * </ul>
     *
     * @param entryId        cart entry identifier
     * @param quantity       new quantity (must be &gt; 0; use the remove endpoint
     *                       instead of passing 0)
     * @param authentication current Spring Security authentication (may be {@code null})
     * @param session        current HTTP session
     * @return JSON response map
     */
    @PostMapping(value = "/cart/update", produces = MediaType.APPLICATION_JSON_VALUE)
    @ResponseBody
    public Map<String, Object> updateCartEntry(
            @RequestParam Long entryId,
            @RequestParam int quantity,
            Authentication authentication,
            HttpSession session) {

        String cartKey = getCartKey(authentication, session);
        log.info("Updating entryId={} to qty={} for cart key='{}'", entryId, quantity, cartKey);

        Map<String, Object> response = new HashMap<>();
        try {
            cartFacade.updateQuantity(cartKey, entryId, quantity);
            int count = cartFacade.getCartItemCount(cartKey);
            response.put("success",   true);
            response.put("message",   "Cart updated");
            response.put("cartCount", count);
        } catch (Exception e) {
            log.error("Failed to update entryId={} for cart key='{}': {}",
                    entryId, cartKey, e.getMessage(), e);
            response.put("success", false);
            response.put("message", "Failed to update cart: " + e.getMessage());
        }
        return response;
    }

    /**
     * Removes a single entry from the cart.
     *
     * <p>Returns a JSON object with:</p>
     * <ul>
     *   <li>{@code success}   – {@code true} on success</li>
     *   <li>{@code message}   – human-readable status message</li>
     *   <li>{@code cartCount} – updated total item count in the cart</li>
     * </ul>
     *
     * @param entryId        cart entry identifier
     * @param authentication current Spring Security authentication (may be {@code null})
     * @param session        current HTTP session
     * @return JSON response map
     */
    @PostMapping(value = "/cart/remove", produces = MediaType.APPLICATION_JSON_VALUE)
    @ResponseBody
    public Map<String, Object> removeFromCart(
            @RequestParam Long entryId,
            Authentication authentication,
            HttpSession session) {

        String cartKey = getCartKey(authentication, session);
        log.info("Removing entryId={} from cart key='{}'", entryId, cartKey);

        Map<String, Object> response = new HashMap<>();
        try {
            cartFacade.removeEntry(getCartKey(authentication, session), entryId);
            int count = cartFacade.getCartItemCount(cartKey);
            response.put("success",   true);
            response.put("message",   "Item removed from cart");
            response.put("cartCount", count);
        } catch (Exception e) {
            log.error("Failed to remove entryId={} from cart key='{}': {}",
                    entryId, cartKey, e.getMessage(), e);
            response.put("success", false);
            response.put("message", "Failed to remove item: " + e.getMessage());
        }
        return response;
    }

    // ─────────────────────────────────────────────────────────────────────────
    // AJAX – coupon endpoints
    // ─────────────────────────────────────────────────────────────────────────

    /**
     * Applies a coupon code to the current cart.
     *
     * <p>Returns a JSON object with:</p>
     * <ul>
     *   <li>{@code success}        – {@code true} when the coupon is valid and applied</li>
     *   <li>{@code message}        – human-readable status message</li>
     *   <li>{@code discountAmount} – monetary discount awarded (as {@link BigDecimal})</li>
     *   <li>{@code newTotal}       – recalculated cart total after discount</li>
     * </ul>
     *
     * @param couponCode     the coupon / voucher code entered by the user
     * @param authentication current Spring Security authentication (may be {@code null})
     * @param session        current HTTP session
     * @return JSON response map
     */
    @PostMapping(value = "/cart/coupon/apply", produces = MediaType.APPLICATION_JSON_VALUE)
    @ResponseBody
    public Map<String, Object> applyCoupon(
            @RequestParam String couponCode,
            Authentication authentication,
            HttpSession session) {

        String cartKey = getCartKey(authentication, session);
        log.info("Applying coupon='{}' to cart key='{}'", couponCode, cartKey);

        Map<String, Object> response = new HashMap<>();
        try {
            CartData updatedCart = cartFacade.applyCoupon(cartKey, couponCode);
            response.put("success",        true);
            response.put("message",        "Coupon applied successfully!");
            response.put("discountAmount", updatedCart.getDiscountAmount());
            response.put("newTotal",       updatedCart.getTotalPrice());
        } catch (Exception e) {
            log.error("Failed to apply coupon='{}' to cart key='{}': {}",
                    couponCode, cartKey, e.getMessage(), e);
            response.put("success",        false);
            response.put("message",        "Invalid or expired coupon: " + e.getMessage());
            response.put("discountAmount", BigDecimal.ZERO);
            response.put("newTotal",       BigDecimal.ZERO);
        }
        return response;
    }

    /**
     * Removes any previously applied coupon from the current cart.
     *
     * <p>Returns a JSON object with:</p>
     * <ul>
     *   <li>{@code success}  – {@code true} when the coupon is cleared</li>
     *   <li>{@code message}  – human-readable status message</li>
     *   <li>{@code newTotal} – recalculated cart total (equal to the pre-discount total)</li>
     * </ul>
     *
     * @param authentication current Spring Security authentication (may be {@code null})
     * @param session        current HTTP session
     * @return JSON response map
     */
    @PostMapping(value = "/cart/coupon/remove", produces = MediaType.APPLICATION_JSON_VALUE)
    @ResponseBody
    public Map<String, Object> removeCoupon(
            Authentication authentication,
            HttpSession session) {

        String cartKey = getCartKey(authentication, session);
        log.info("Removing coupon from cart key='{}'", cartKey);

        Map<String, Object> response = new HashMap<>();
        try {
            CartData updatedCart = cartFacade.removeCoupon(cartKey);
            response.put("success",  true);
            response.put("message",  "Coupon removed");
            response.put("newTotal", updatedCart.getTotalPrice());
        } catch (Exception e) {
            log.error("Failed to remove coupon from cart key='{}': {}",
                    cartKey, e.getMessage(), e);
            response.put("success", false);
            response.put("message", "Failed to remove coupon: " + e.getMessage());
        }
        return response;
    }

    // ─────────────────────────────────────────────────────────────────────────
    // AJAX – cart count endpoint
    // ─────────────────────────────────────────────────────────────────────────

    /**
     * Returns the current number of distinct items in the cart.
     *
     * <p>Useful for updating a navbar badge without a full page reload.</p>
     *
     * @param authentication current Spring Security authentication (may be {@code null})
     * @param session        current HTTP session
     * @return item count (or {@code 0} on error)
     */
    @GetMapping(value = "/cart/count", produces = MediaType.APPLICATION_JSON_VALUE)
    @ResponseBody
    public Integer getCartCount(
            Authentication authentication,
            HttpSession session) {

        String cartKey = getCartKey(authentication, session);
        try {
            return cartFacade.getCartItemCount(cartKey);
        } catch (Exception e) {
            log.error("Failed to get cart count for key='{}': {}", cartKey, e.getMessage(), e);
            return 0;
        }
    }

    // ─────────────────────────────────────────────────────────────────────────
    // Private helpers
    // ─────────────────────────────────────────────────────────────────────────

    /**
     * Resolves the cart lookup key for the current request.
     *
     * <p>The key is the authenticated principal's name (typically the user's email address)
     * when the user is fully authenticated (i.e. not the {@code "anonymousUser"} principal).
     * For anonymous sessions the HTTP session ID is used instead.</p>
     *
     * @param authentication current Spring Security authentication object (may be {@code null})
     * @param session        current HTTP session
     * @return a non-null string that uniquely identifies the cart
     */
    private String getCartKey(Authentication authentication, HttpSession session) {
        if (authentication != null
                && authentication.isAuthenticated()
                && !"anonymousUser".equals(authentication.getPrincipal())) {
            return authentication.getName();
        }
        return session.getId();
    }
}
