package com.electronicstore.web.controller;

import com.electronicstore.facades.ProductFacade;
import com.electronicstore.facades.dto.ProductData;
import lombok.extern.slf4j.Slf4j;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.data.domain.Page;
import org.springframework.data.domain.PageRequest;
import org.springframework.data.domain.Sort;
import org.springframework.http.ResponseEntity;
import org.springframework.stereotype.Controller;
import org.springframework.ui.Model;
import org.springframework.web.bind.annotation.*;

import java.math.BigDecimal;
import java.util.*;
import java.util.stream.Collectors;

/**
 * Controller for product search functionality in the Electronics Store.
 * Handles full search, autocomplete suggestions, and popular search terms.
 *
 * <p>Supports pagination, sorting, and optional filters including category,
 * brand, and price range. Autocomplete suggestions are served via a dedicated
 * JSON endpoint; popular search terms are returned from a hardcoded list.</p>
 *
 * @author Electronics Store Team
 * @version 1.0
 * @since 1.0
 */
@Controller
@Slf4j
public class SearchController {

    @Autowired
    private ProductFacade productFacade;

    /** Hardcoded list of popular search terms surfaced in the UI search bar. */
    private static final List<String> POPULAR_SEARCHES = List.of(
        "iPhone", "Samsung Galaxy", "Laptop", "Headphones", "Smart TV",
        "iPad", "Gaming Mouse", "Mechanical Keyboard", "Wireless Earbuds", "Monitor"
    );

    // -------------------------------------------------------------------------
    // Search page
    // -------------------------------------------------------------------------

    /**
     * Handles full-text product search with optional filters and pagination.
     *
     * <p>If the underlying facade call throws an exception the method gracefully
     * degrades to an empty {@link Page} so the view can still render a
     * "no results" state rather than a 500 error page.</p>
     *
     * @param q         the search query string (may be empty)
     * @param page      zero-indexed page number (default {@code 0})
     * @param size      number of results per page (default {@code 12})
     * @param sort      sort key: {@code price_asc}, {@code price_desc},
     *                  {@code rating}, {@code newest}, or {@code null} / anything
     *                  else for alphabetical name ascending
     * @param category  optional category filter (informational; stored in model)
     * @param brand     optional brand filter (informational; stored in model)
     * @param minPrice  optional minimum price filter (informational; stored in model)
     * @param maxPrice  optional maximum price filter (informational; stored in model)
     * @param model     the Spring MVC {@link Model}
     * @return the logical view name {@code "search/results"}
     */
    @GetMapping("/search")
    public String search(
            @RequestParam(required = false, defaultValue = "") String q,
            @RequestParam(defaultValue = "0") int page,
            @RequestParam(defaultValue = "12") int size,
            @RequestParam(required = false) String sort,
            @RequestParam(required = false) String category,
            @RequestParam(required = false) String brand,
            @RequestParam(required = false) BigDecimal minPrice,
            @RequestParam(required = false) BigDecimal maxPrice,
            Model model) {

        log.info("Search request: q='{}', page={}, size={}, sort={}", q, page, size, sort);

        Sort sortObj = buildSort(sort);
        Page<ProductData> searchResults;

        try {
            searchResults = productFacade.searchProducts(q, PageRequest.of(page, size, sortObj));
        } catch (Exception e) {
            log.error("Search error for query '{}': {}", q, e.getMessage(), e);
            searchResults = Page.empty();
        }

        // Collect active filter parameters into a map for view consumption
        Map<String, Object> filters = new LinkedHashMap<>();
        filters.put("q", q);
        filters.put("category", category);
        filters.put("brand", brand);
        filters.put("minPrice", minPrice);
        filters.put("maxPrice", maxPrice);
        filters.put("sort", sort);

        model.addAttribute("searchResults", searchResults);
        model.addAttribute("keyword", q);
        model.addAttribute("filters", filters);
        model.addAttribute("totalResults", searchResults.getTotalElements());
        model.addAttribute("currentPage", page);
        model.addAttribute("totalPages", searchResults.getTotalPages());

        return "search/results";
    }

    // -------------------------------------------------------------------------
    // Autocomplete suggestions (JSON)
    // -------------------------------------------------------------------------

    /**
     * Returns autocomplete suggestions for the given partial search query.
     *
     * <p>Returns an empty list if the query is shorter than 2 characters to
     * avoid triggering expensive searches on single keystrokes. Suggestions are
     * derived from product names returned by the top-5 search results.</p>
     *
     * @param q the partial search query
     * @return {@link ResponseEntity} containing a deduplicated list of product-name
     *         suggestions (at most 5 entries), or an empty list on short input or error
     */
    @GetMapping("/search/suggestions")
    @ResponseBody
    public ResponseEntity<List<String>> suggestions(
            @RequestParam(required = false, defaultValue = "") String q) {

        if (q.length() < 2) {
            return ResponseEntity.ok(List.of());
        }

        try {
            Page<ProductData> results = productFacade.searchProducts(q, PageRequest.of(0, 5));
            List<String> suggestions = results.getContent().stream()
                    .map(ProductData::getName)
                    .filter(Objects::nonNull)
                    .distinct()
                    .collect(Collectors.toList());
            return ResponseEntity.ok(suggestions);
        } catch (Exception e) {
            log.error("Error fetching suggestions for '{}': {}", q, e.getMessage(), e);
            return ResponseEntity.ok(List.of());
        }
    }

    // -------------------------------------------------------------------------
    // Popular search terms (JSON)
    // -------------------------------------------------------------------------

    /**
     * Returns a hardcoded list of popular search terms suitable for rendering
     * as "trending searches" or quick-select chips in the UI search bar.
     *
     * @return {@link ResponseEntity} containing the {@link #POPULAR_SEARCHES} list
     */
    @GetMapping("/search/popular")
    @ResponseBody
    public ResponseEntity<List<String>> popularSearches() {
        return ResponseEntity.ok(POPULAR_SEARCHES);
    }

    // -------------------------------------------------------------------------
    // Helpers
    // -------------------------------------------------------------------------

    /**
     * Translates a sort-key string into a Spring Data {@link Sort} descriptor.
     *
     * <p>Supported values:
     * <ul>
     *   <li>{@code price_asc}  – price ascending</li>
     *   <li>{@code price_desc} – price descending</li>
     *   <li>{@code rating}     – average rating descending</li>
     *   <li>{@code newest}     – creation date descending</li>
     *   <li>anything else / {@code null} – product name ascending</li>
     * </ul>
     *
     * @param sort the sort key supplied by the caller
     * @return the corresponding {@link Sort} object
     */
    private Sort buildSort(String sort) {
        if (sort == null) {
            return Sort.by("name").ascending();
        }
        return switch (sort) {
            case "price_asc"  -> Sort.by("price").ascending();
            case "price_desc" -> Sort.by("price").descending();
            case "rating"     -> Sort.by("averageRating").descending();
            case "newest"     -> Sort.by("createdAt").descending();
            default           -> Sort.by("name").ascending();
        };
    }
}
