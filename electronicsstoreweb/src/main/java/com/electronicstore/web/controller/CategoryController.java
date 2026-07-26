package com.electronicstore.web.controller;

import com.electronicstore.facades.CategoryFacade;
import com.electronicstore.facades.ProductFacade;
import com.electronicstore.facades.dto.CategoryData;
import com.electronicstore.facades.dto.ProductData;
import lombok.extern.slf4j.Slf4j;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.data.domain.Page;
import org.springframework.data.domain.PageRequest;
import org.springframework.data.domain.Pageable;
import org.springframework.data.domain.Sort;
import org.springframework.stereotype.Controller;
import org.springframework.ui.Model;
import org.springframework.web.bind.annotation.GetMapping;
import org.springframework.web.bind.annotation.PathVariable;
import org.springframework.web.bind.annotation.RequestParam;

import java.util.Collections;
import java.util.List;

/**
 * Spring MVC controller responsible for category-related web endpoints.
 *
 * <p>Provides two views:</p>
 * <ol>
 *   <li>A paginated product listing scoped to a single category
 *       ({@code GET /category/{slug}})</li>
 *   <li>An overview of all categories ({@code GET /categories})</li>
 * </ol>
 *
 * <p>{@link CategoryFacade} is declared as {@code required = false} so that the
 * application can start without it; when absent, the all-categories view will
 * simply render an empty list and category metadata will be omitted from the
 * per-category view.</p>
 *
 * @author Electronics Store Team
 * @since 1.0
 */
@Controller
@Slf4j
public class CategoryController {

    @Autowired
    private ProductFacade productFacade;

    @Autowired(required = false)
    private CategoryFacade categoryFacade;

    // ─────────────────────────────────────────────────────────────────────────
    // Endpoints
    // ─────────────────────────────────────────────────────────────────────────

    /**
     * Renders a paginated product listing for the category identified by {@code slug}.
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
     * <p>Model attributes added:</p>
     * <ul>
     *   <li>{@code categorySlug}  – the raw slug value from the URL path</li>
     *   <li>{@code category}      – {@link CategoryData} for the slug (if
     *                               {@link CategoryFacade} is available)</li>
     *   <li>{@code products}      – {@link Page} of {@link ProductData}</li>
     *   <li>{@code currentPage}   – zero-based current page index</li>
     *   <li>{@code totalPages}    – total number of pages available</li>
     *   <li>{@code totalElements} – total number of products in the category</li>
     *   <li>{@code sort}          – active sort parameter string</li>
     * </ul>
     *
     * @param slug  URL-friendly category identifier
     * @param page  zero-based page number (default {@code 0})
     * @param size  number of products per page (default {@code 12})
     * @param sort  sort key string (optional)
     * @param model Spring MVC model
     * @return logical view name {@code "product/list"}
     */
    @GetMapping("/category/{slug}")
    public String productsByCategory(
            @PathVariable String slug,
            @RequestParam(defaultValue = "0") int page,
            @RequestParam(defaultValue = "12") int size,
            @RequestParam(required = false) String sort,
            Model model) {

        log.info("Loading products for category slug='{}', page={}, size={}, sort={}",
                slug, page, size, sort);

        Sort sortObj   = buildSort(sort);
        Pageable pageable = PageRequest.of(page, size, sortObj);

        // ── Category metadata (optional) ─────────────────────────────────────
        if (categoryFacade != null) {
            try {
                CategoryData currentCategory = categoryFacade.getCategoryBySlug(slug).orElse(null);
                model.addAttribute("category", currentCategory);
            } catch (Exception e) {
                log.warn("Could not load category metadata for slug='{}': {}", slug, e.getMessage());
            }
        }

        // ── Paginated products ───────────────────────────────────────────────
        Page<ProductData> products;
        try {
            products = productFacade.getProductsByCategorySlug(slug, pageable);
            log.debug("Found {} products in category '{}'", products.getTotalElements(), slug);
        } catch (Exception e) {
            log.error("Error loading products for category='{}': {}", slug, e.getMessage(), e);
            products = Page.empty(pageable);
        }

        model.addAttribute("categorySlug",   slug);
        model.addAttribute("products",       products);
        model.addAttribute("currentPage",    products.getNumber());
        model.addAttribute("totalPages",     products.getTotalPages());
        model.addAttribute("totalElements",  products.getTotalElements());
        model.addAttribute("sort",           sort);

        return "product/list";
    }

    /**
     * Renders an overview page listing all available categories.
     *
     * <p>When {@link CategoryFacade} is available the full list of
     * {@link CategoryData} objects is fetched; otherwise an empty list is used so
     * the view still renders without errors.</p>
     *
     * <p>Model attributes added:</p>
     * <ul>
     *   <li>{@code categories} – {@link List} of {@link CategoryData} (may be empty)</li>
     * </ul>
     *
     * @param model Spring MVC model
     * @return logical view name {@code "category/all"}
     */
    @GetMapping("/categories")
    public String allCategories(Model model) {
        log.info("Loading all categories page");

        List<CategoryData> categories;
        if (categoryFacade != null) {
            try {
                categories = categoryFacade.getAllCategories();
                log.debug("Loaded {} categories", categories.size());
            } catch (Exception e) {
                log.error("Error loading categories: {}", e.getMessage(), e);
                categories = Collections.emptyList();
            }
        } else {
            log.warn("CategoryFacade not available – returning empty category list");
            categories = Collections.emptyList();
        }

        model.addAttribute("categories", categories);
        return "category/all";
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
