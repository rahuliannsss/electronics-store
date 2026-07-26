package com.electronicstore.web.controller;

import com.electronicstore.facades.ProductFacade;
import com.electronicstore.facades.ReviewFacade;
import com.electronicstore.facades.WishlistFacade;
import com.electronicstore.facades.dto.ProductData;
import com.electronicstore.facades.dto.ReviewData;
import lombok.extern.slf4j.Slf4j;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.data.domain.Page;
import org.springframework.data.domain.PageRequest;
import org.springframework.data.domain.Pageable;
import org.springframework.data.domain.Sort;
import org.springframework.security.access.prepost.PreAuthorize;
import org.springframework.security.core.Authentication;
import org.springframework.security.core.annotation.AuthenticationPrincipal;
import org.springframework.stereotype.Controller;
import org.springframework.ui.Model;
import org.springframework.web.bind.annotation.GetMapping;
import org.springframework.web.bind.annotation.PathVariable;
import org.springframework.web.bind.annotation.PostMapping;
import org.springframework.web.bind.annotation.RequestParam;
import org.springframework.web.servlet.mvc.support.RedirectAttributes;

import java.math.BigDecimal;
import java.util.HashMap;
import java.util.List;
import java.util.Map;
import java.util.NoSuchElementException;
import java.util.Objects;

/**
 * Spring MVC controller responsible for all product-related web endpoints.
 *
 * <p>Covers four functional areas:</p>
 * <ol>
 *   <li>Paginated and filterable product listing ({@code GET /products})</li>
 *   <li>Single-product detail view ({@code GET /product/{slug}})</li>
 *   <li>Authenticated review submission ({@code POST /product/{id}/review})</li>
 *   <li>Quick-search redirect ({@code GET /product/search})</li>
 * </ol>
 *
 * <p>All facade dependencies are injected via field injection. {@link WishlistFacade}
 * is declared as {@code required = false} to allow the application to start even when
 * the wishlist module is not deployed.</p>
 *
 * @author Electronics Store Team
 * @since 1.0
 */
@Controller
@Slf4j
public class ProductController {

    @Autowired
    private ProductFacade productFacade;

    @Autowired
    private ReviewFacade reviewFacade;

    @Autowired(required = false)
    private WishlistFacade wishlistFacade;

    // ─────────────────────────────────────────────────────────────────────────
    // Constants
    // ─────────────────────────────────────────────────────────────────────────

    private static final int REVIEW_PAGE_SIZE      = 5;
    private static final int RELATED_PRODUCTS_SIZE = 4;

    // ─────────────────────────────────────────────────────────────────────────
    // Endpoints
    // ─────────────────────────────────────────────────────────────────────────

    /**
     * Lists products with optional filtering and sorting.
     *
     * <p>Supported {@code sort} parameter values:</p>
     * <ul>
     *   <li>{@code price_asc}  – price ascending</li>
     *   <li>{@code price_desc} – price descending</li>
     *   <li>{@code rating}     – average rating descending</li>
     *   <li>{@code newest}     – creation date descending</li>
     *   <li>anything else / absent – product name ascending (default)</li>
     * </ul>
     *
     * <p>When at least one filter parameter is non-null this method delegates to
     * {@code ProductFacade#filterProducts}; otherwise it calls
     * {@code ProductFacade#getAllProducts} for an unfiltered page.</p>
     *
     * <p>Model attributes added:</p>
     * <ul>
     *   <li>{@code products}       – {@link Page} of {@link ProductData}</li>
     *   <li>{@code currentPage}    – zero-based current page index</li>
     *   <li>{@code totalPages}     – total number of pages</li>
     *   <li>{@code totalElements}  – total number of matching products</li>
     *   <li>{@code filters}        – {@link Map} containing all active filter parameters</li>
     *   <li>{@code sort}           – active sort parameter string</li>
     * </ul>
     *
     * @param page         zero-based page number (default {@code 0})
     * @param size         page size (default {@code 12})
     * @param sort         sort key string (optional)
     * @param category     category slug filter (optional)
     * @param brand        brand name filter (optional)
     * @param minPrice     minimum price filter (optional)
     * @param maxPrice     maximum price filter (optional)
     * @param ram          RAM specification filter (optional)
     * @param storage      storage specification filter (optional)
     * @param color        color filter (optional)
     * @param rating       minimum average-rating filter (optional)
     * @param availability availability status filter (optional)
     * @param model        Spring MVC model
     * @return logical view name {@code "product/list"}
     */
    /**
     * SEO-friendly category URL mapping.
     */
    @GetMapping("/products/category/{categorySlug}")
    public String listProductsByCategory(@PathVariable String categorySlug) {
        return "forward:/products?category=" + categorySlug;
    }

    @GetMapping("/products")
    public String listProducts(
            @RequestParam(defaultValue = "0") int page,
            @RequestParam(defaultValue = "12") int size,
            @RequestParam(required = false) String sort,
            @RequestParam(required = false) String category,
            @RequestParam(required = false) String brand,
            @RequestParam(required = false) BigDecimal minPrice,
            @RequestParam(required = false) BigDecimal maxPrice,
            @RequestParam(required = false) String ram,
            @RequestParam(required = false) String storage,
            @RequestParam(required = false) String color,
            @RequestParam(required = false) Double rating,
            @RequestParam(required = false) String availability,
            Model model) {

        log.info("Listing products – page={}, size={}, sort={}, category={}, brand={}",
                page, size, sort, category, brand);

        Sort sortObj = buildSort(sort);
        Pageable pageable = PageRequest.of(page, size, sortObj);

        boolean hasFilter = category != null || brand != null || minPrice != null
                || maxPrice != null || ram != null || storage != null
                || color != null || rating != null || availability != null;

        Page<ProductData> products;
        try {
            if (hasFilter) {
                products = productFacade.filterProducts(
                        category, brand, minPrice, maxPrice, ram, storage, color, rating,
                        availability, pageable);
            } else {
                products = productFacade.getAllProducts(pageable);
            }
        } catch (Exception e) {
            log.error("Error retrieving product listing: {}", e.getMessage(), e);
            products = Page.empty(pageable);
        }

        // Build a filter map for round-trip use in the view's pagination links
        Map<String, Object> filters = new HashMap<>();
        filters.put("category",     category);
        filters.put("brand",        brand);
        filters.put("minPrice",     minPrice);
        filters.put("maxPrice",     maxPrice);
        filters.put("ram",          ram);
        filters.put("storage",      storage);
        filters.put("color",        color);
        filters.put("rating",       rating);
        filters.put("availability", availability);
        filters.values().removeIf(Objects::isNull);  // keep the map clean

        model.addAttribute("products",      products);
        model.addAttribute("currentPage",   products.getNumber());
        model.addAttribute("totalPages",    products.getTotalPages());
        model.addAttribute("totalElements", products.getTotalElements());
        model.addAttribute("filters",       filters);
        model.addAttribute("sort",          sort);

        return "product/list";
    }

    /**
     * Renders the detail page for a single product identified by its URL slug.
     *
     * <p>Also loads:</p>
     * <ul>
     *   <li>A paginated list of customer reviews</li>
     *   <li>Up to {@value #RELATED_PRODUCTS_SIZE} products from the same category</li>
     *   <li>Whether the currently authenticated user has this product in their wishlist
     *       (only when {@link WishlistFacade} is available and the user is authenticated)</li>
     * </ul>
     *
     * @param slug           URL-friendly product slug
     * @param reviewPage     zero-based review page number (default {@code 0})
     * @param model          Spring MVC model
     * @param authentication current Spring Security authentication (may be {@code null})
     * @return logical view name {@code "product/detail"}
     * @throws NoSuchElementException if no product with the given slug is found
     */
    @GetMapping("/product/{slug}")
    public String productDetail(
            @PathVariable String slug,
            @RequestParam(defaultValue = "0") int reviewPage,
            Model model,
            Authentication authentication) {

        log.info("Loading product detail for slug='{}'", slug);

        String email = (authentication != null && authentication.isAuthenticated() && !"anonymousUser".equals(authentication.getPrincipal())) ? authentication.getName() : null;
        ProductData product = productFacade.getProductBySlug(slug, email).orElse(null);
        if (product == null) {
            log.warn("Product not found for slug='{}'", slug);
            throw new NoSuchElementException("Product not found: " + slug);
        }

        // ── Reviews ──────────────────────────────────────────────────────────
        Page<ReviewData> reviews;
        try {
            reviews = reviewFacade.getReviewsByProduct(
                    product.getId(), PageRequest.of(reviewPage, REVIEW_PAGE_SIZE));
        } catch (Exception e) {
            log.error("Error loading reviews for product id={}: {}", product.getId(), e.getMessage(), e);
            reviews = Page.empty();
        }

        // ── Related products ─────────────────────────────────────────────────
        List<ProductData> relatedProducts;
        try {
            relatedProducts = productFacade
                    .getProductsByCategorySlug(
                            product.getCategorySlug(),
                            PageRequest.of(0, RELATED_PRODUCTS_SIZE))
                    .getContent();
        } catch (Exception e) {
            log.error("Error loading related products for category='{}': {}",
                    product.getCategorySlug(), e.getMessage(), e);
            relatedProducts = List.of();
        }

        // ── Wishlist status ──────────────────────────────────────────────────
        boolean isInWishlist = false;
        if (wishlistFacade != null
                && authentication != null
                && authentication.isAuthenticated()
                && !"anonymousUser".equals(authentication.getPrincipal())) {
            try {
                isInWishlist = wishlistFacade.isInWishlist(
                        authentication.getName(), product.getId());
            } catch (Exception e) {
                log.error("Error checking wishlist status for user='{}', productId={}: {}",
                        authentication.getName(), product.getId(), e.getMessage(), e);
            }
        }

        model.addAttribute("product",         product);
        model.addAttribute("reviews",         reviews);
        model.addAttribute("relatedProducts", relatedProducts);
        model.addAttribute("isInWishlist",    isInWishlist);

        return "product/detail";
    }

    /**
     * Accepts and persists a customer review for the specified product.
     *
     * <p>Requires the caller to hold the {@code ROLE_CUSTOMER} authority (enforced via
     * {@link PreAuthorize}). After successfully saving the review a flash message is
     * added and the browser is redirected to the product detail page. If the product
     * slug cannot be resolved the browser falls back to {@code /products}.</p>
     *
     * @param id                 numeric product identifier
     * @param rating             star rating (1–5)
     * @param comment            review body text
     * @param title              review headline
     * @param authentication     current Spring Security authentication
     * @param redirectAttributes used to pass success/error flash messages
     * @return a redirect to the product detail page, or {@code "redirect:/products"} as fallback
     */
    @PostMapping("/product/{id}/review")
    @PreAuthorize("hasRole('ROLE_CUSTOMER')")
    public String addReview(
            @PathVariable Long id,
            @RequestParam int rating,
            @RequestParam String comment,
            @RequestParam String title,
            Authentication authentication,
            RedirectAttributes redirectAttributes) {

        log.info("Adding review for productId={} by user='{}'", id, authentication.getName());

        ReviewData reviewData = new ReviewData();
        reviewData.setRating(rating);
        reviewData.setComment(comment);
        reviewData.setTitle(title);

        try {
            reviewFacade.addReview(authentication.getName(), id, reviewData.getRating(), reviewData.getTitle(), reviewData.getComment());
            redirectAttributes.addFlashAttribute("reviewSuccess", "Review submitted successfully!");
            log.info("Review added for productId={} by user='{}'", id, authentication.getName());
        } catch (Exception e) {
            log.error("Failed to add review for productId={}: {}", id, e.getMessage(), e);
            redirectAttributes.addFlashAttribute("reviewError",
                    "Failed to submit review. Please try again.");
        }

        // Resolve the product slug to build the redirect URL
        try {
            ProductData product = productFacade.getProductById(id).orElse(null);
            if (product != null && product.getSlug() != null) {
                return "redirect:/product/" + product.getSlug();
            }
        } catch (Exception e) {
            log.warn("Could not resolve slug for productId={}, falling back to listing: {}",
                    id, e.getMessage());
        }

        return "redirect:/products";
    }

    /**
     * Redirects a quick-search query to the full search page.
     *
     * <p>This endpoint exists as a convenience target for lightweight search widgets
     * (e.g., a navbar search box) that do not need to hit the full search controller
     * directly.</p>
     *
     * @param q the raw search query string
     * @return a redirect to {@code /search?q=<q>}
     */
    @GetMapping("/product/search")
    public String quickSearch(@RequestParam("q") String q) {
        log.debug("Quick search redirect for query='{}'", q);
        return "redirect:/search?q=" + q;
    }

    // ─────────────────────────────────────────────────────────────────────────
    // Private helpers
    // ─────────────────────────────────────────────────────────────────────────

    /**
     * Translates a sort-key string into a Spring Data {@link Sort} descriptor.
     *
     * <table border="1">
     *   <tr><th>sort param</th><th>Sort descriptor</th></tr>
     *   <tr><td>{@code price_asc}</td><td>price ASC</td></tr>
     *   <tr><td>{@code price_desc}</td><td>price DESC</td></tr>
     *   <tr><td>{@code rating}</td><td>averageRating DESC</td></tr>
     *   <tr><td>{@code newest}</td><td>createdAt DESC</td></tr>
     *   <tr><td>(default)</td><td>name ASC</td></tr>
     * </table>
     *
     * @param sort raw sort parameter value (may be {@code null})
     * @return corresponding {@link Sort} object
     */
    private Sort buildSort(String sort) {
        if (sort == null) {
            return Sort.by(Sort.Direction.ASC, "name");
        }
        return switch (sort) {
            case "price_asc"  -> Sort.by(Sort.Direction.ASC,  "price");
            case "price_desc" -> Sort.by(Sort.Direction.DESC, "price");
            case "rating"     -> Sort.by(Sort.Direction.DESC, "averageRating");
            case "newest"     -> Sort.by(Sort.Direction.DESC, "createdAt");
            default           -> Sort.by(Sort.Direction.ASC,  "name");
        };
    }
}
