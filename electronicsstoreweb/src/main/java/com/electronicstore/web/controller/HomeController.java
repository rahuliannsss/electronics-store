package com.electronicstore.web.controller;

import com.electronicstore.facades.ProductFacade;
import com.electronicstore.facades.dto.ProductData;
import lombok.extern.slf4j.Slf4j;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.data.domain.PageRequest;
import org.springframework.data.domain.Sort;
import org.springframework.stereotype.Controller;
import org.springframework.ui.Model;
import org.springframework.web.bind.annotation.GetMapping;

import java.util.List;

/**
 * Controller for the home page of the Electronics Store application.
 *
 * <p>Populates the home page with featured products, new arrivals, on-sale products,
 * category listings, and curated brand listings. Each data-loading section is
 * individually guarded with try/catch so that a failure in one section does not
 * prevent the rest of the page from rendering.</p>
 *
 * @author Electronics Store Team
 * @since 1.0
 */
@Controller
@Slf4j
public class HomeController {

    @Autowired
    private ProductFacade productFacade;

    /**
     * Handles {@code GET /} requests and renders the application home page.
     *
     * <p>The following model attributes are populated:</p>
     * <ul>
     *   <li>{@code featuredProducts} – up to 12 featured {@link ProductData} items</li>
     *   <li>{@code newArrivals}     – up to 8 newest {@link ProductData} items</li>
     *   <li>{@code onSaleProducts}  – up to 8 on-sale {@link ProductData} items sorted
     *                                 by descending discount percentage</li>
     *   <li>{@code brands}          – a static list of well-known brand names</li>
     * </ul>
     *
     * <p>If any data-loading step fails the corresponding attribute is set to an empty
     * list so the view can still render gracefully.</p>
     *
     * @param model the Spring MVC {@link Model} to be populated
     * @return the logical view name {@code "home/index"}
     */
    @GetMapping("/")
    public String home(Model model) {
        log.info("Loading home page");

        // ── Featured products ────────────────────────────────────────────────
        try {
            List<ProductData> featuredProducts = productFacade.getFeaturedProducts(12);
            model.addAttribute("featuredProducts", featuredProducts);
            log.debug("Loaded {} featured products", featuredProducts.size());
        } catch (Exception e) {
            log.error("Error loading featured products: {}", e.getMessage(), e);
            model.addAttribute("featuredProducts", List.of());
        }

        // ── New arrivals ─────────────────────────────────────────────────────
        try {
            List<ProductData> newArrivals = productFacade.getNewArrivals(8);
            model.addAttribute("newArrivals", newArrivals);
            log.debug("Loaded {} new arrivals", newArrivals.size());
        } catch (Exception e) {
            log.error("Error loading new arrivals: {}", e.getMessage(), e);
            model.addAttribute("newArrivals", List.of());
        }

        // ── On-sale products ─────────────────────────────────────────────────
        try {
            var onSaleProducts = productFacade.getOnSaleProducts(
                    PageRequest.of(0, 8, Sort.by("discountPercent").descending()));
            model.addAttribute("onSaleProducts", onSaleProducts.getContent());
            log.debug("Loaded {} on-sale products", onSaleProducts.getNumberOfElements());
        } catch (Exception e) {
            log.error("Error loading on-sale products: {}", e.getMessage(), e);
            model.addAttribute("onSaleProducts", List.of());
        }

        // ── Static brand list ────────────────────────────────────────────────
        model.addAttribute("brands",
                List.of("Apple", "Samsung", "Sony", "Dell", "HP", "Lenovo", "OnePlus", "Xiaomi"));

        log.debug("Home page model populated successfully");
        return "home/index";
    }
}
