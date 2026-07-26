package com.electronicstore.facades;

import com.electronicstore.core.dao.InventoryDAO;
import com.electronicstore.core.model.*;
import com.electronicstore.core.service.*;
import com.electronicstore.facades.dto.ProductData;
import com.fasterxml.jackson.core.type.TypeReference;
import com.fasterxml.jackson.databind.ObjectMapper;
import lombok.RequiredArgsConstructor;
import lombok.extern.slf4j.Slf4j;
import org.springframework.data.domain.Page;
import org.springframework.data.domain.Pageable;
import org.springframework.stereotype.Component;

import java.math.BigDecimal;
import java.time.format.DateTimeFormatter;
import java.util.*;

/**
 * ProductFacade — SAP Hybris Facade Layer.
 * Converts ProductModel ↔ ProductData DTO.
 * Controllers depend ONLY on this facade, never on core services directly.
 */
@Component
@RequiredArgsConstructor
@Slf4j
public class ProductFacade {

    private final ProductService productService;
    private final WishlistService wishlistService;
    private final InventoryDAO inventoryDAO;
    private final com.electronicstore.core.service.CategoryService categoryService;
    private final com.electronicstore.core.dao.BrandDAO brandDAO;
    private final ObjectMapper objectMapper;

    private static final DateTimeFormatter DATE_FMT = DateTimeFormatter.ofPattern("dd MMM yyyy");

    // ── Public API ─────────────────────────────────────────────────────────────

    public Page<ProductData> getProductsPage(Pageable pageable) {
        return productService.getAllProducts(pageable).map(p -> convert(p, null));
    }

    public Page<ProductData> getProductsByCategorySlug(String slug, Pageable pageable) {
        return productService.getProductsByCategorySlug(slug, pageable).map(p -> convert(p, null));
    }

    public Page<ProductData> searchProducts(String keyword, Pageable pageable) {
        return productService.searchProducts(keyword, pageable).map(p -> convert(p, null));
    }

    /**
     * Filter products by slug-based category/brand — matches ProductController signature.
     */
    public Page<ProductData> filterProducts(String categorySlug, String brandSlug,
            BigDecimal minPrice, BigDecimal maxPrice, String ram, String storage,
            String color, Double minRating, String availability, Pageable pageable) {
        // Resolve slug IDs for the service layer
        Long categoryId = null;
        Long brandId = null;
        if (categorySlug != null && !categorySlug.isBlank()) {
            // resolve via service
            var cats = productService.getCategoryIdBySlug(categorySlug);
            categoryId = cats;
        }
        if (brandSlug != null && !brandSlug.isBlank()) {
            var bid = productService.getBrandIdBySlug(brandSlug);
            brandId = bid;
        }
        final boolean inStockOnly = "in_stock".equalsIgnoreCase(availability);
        return productService.filterProducts(categoryId, brandId, minPrice, maxPrice,
                ram, storage, color, minRating, pageable).map(p -> convert(p, null));
    }

    /** Alias used by ProductController without availability filter. */
    public Page<ProductData> getAllProducts(Pageable pageable) {
        return productService.getAllProducts(pageable).map(p -> convert(p, null));
    }

    public Optional<ProductData> getProductBySlug(String slug, String currentUserEmail) {
        return productService.getProductBySlug(slug).map(p -> {
            productService.incrementViewCount(p.getId());
            return convert(p, currentUserEmail);
        });
    }

    public Optional<ProductData> getProductById(Long id) {
        return productService.getProductById(id).map(p -> convert(p, null));
    }

    public List<ProductData> getFeaturedProducts(int limit) {
        return productService.getFeaturedProducts(limit).stream().map(p -> convert(p, null)).toList();
    }

    public List<ProductData> getNewArrivals(int limit) {
        return productService.getNewArrivals(limit).stream().map(p -> convert(p, null)).toList();
    }

    public Page<ProductData> getOnSaleProducts(Pageable pageable) {
        return productService.getOnSaleProducts(pageable).map(p -> convert(p, null));
    }

    public List<ProductData> getRelatedProducts(Long productId, int limit) {
        return productService.getRelatedProducts(productId, limit).stream().map(p -> convert(p, null)).toList();
    }

    public List<String> getSearchSuggestions(String prefix, int limit) {
        return productService.getSearchSuggestions(prefix, limit);
    }

    public ProductData saveProduct(ProductData data) {
        ProductModel product;
        if (data.getId() != null) {
            product = productService.getProductById(data.getId()).orElse(new ProductModel());
        } else {
            product = new ProductModel();
        }

        product.setName(data.getName());
        product.setSku(data.getSku());
        // Generate slug if empty
        if (data.getSlug() == null || data.getSlug().isBlank()) {
            product.setSlug(data.getName().toLowerCase().replaceAll("[^a-z0-9]+", "-"));
        } else {
            product.setSlug(data.getSlug());
        }
        product.setDescription(data.getDescription());
        product.setShortDescription(data.getShortDescription());
        product.setRegularPrice(data.getRegularPrice());
        product.setSalePrice(data.getSalePrice());
        product.setMainImageUrl(data.getMainImageUrl());
        product.setActive(data.isActive());

        if (data.getCategoryId() != null) {
            categoryService.getCategoryById(data.getCategoryId()).ifPresent(product::setCategory);
        }
        if (data.getBrandId() != null) {
            brandDAO.findById(data.getBrandId()).ifPresent(product::setBrand);
        }

        ProductModel saved = productService.saveProduct(product);

        // Update inventory
        InventoryModel inv = inventoryDAO.findByProduct(saved).orElse(new InventoryModel());
        inv.setProduct(saved);
        inv.setStockQuantity(data.getStockQuantity() != null ? data.getStockQuantity() : 0);
        inventoryDAO.save(inv);

        return convert(saved, null);
    }

    public void deleteProduct(Long id) {
        productService.deleteProduct(id);
    }

    public long getTotalProductCount() {
        return productService.getTotalProductCount();
    }

    public long getOutOfStockCount() {
        return productService.getOutOfStockCount();
    }

    // ── Converter ──────────────────────────────────────────────────────────────

    public ProductData convert(ProductModel product, String currentUserEmail) {
        if (product == null) return null;

        InventoryModel inv = inventoryDAO.findByProduct(product).orElse(null);
        int stock = inv != null ? inv.getAvailableQuantity() : 0;
        boolean inStock = stock > 0;
        boolean lowStock = inv != null && inv.isLowStock();
        String stockStatus = !inStock ? "OUT_OF_STOCK" : (lowStock ? "LOW_STOCK" : "IN_STOCK");

        BigDecimal effective = product.getSalePrice() != null ? product.getSalePrice() : product.getRegularPrice();
        BigDecimal savings = product.getSalePrice() != null
                ? product.getRegularPrice().subtract(product.getSalePrice()) : BigDecimal.ZERO;

        List<String> imageList = new ArrayList<>();
        if (product.getMainImageUrl() != null) imageList.add(product.getMainImageUrl());
        if (product.getImageUrls() != null && !product.getImageUrls().isBlank()) {
            Arrays.stream(product.getImageUrls().split(",")).map(String::trim)
                    .filter(s -> !s.isBlank()).forEach(imageList::add);
        }

        Map<String, String> specs = new LinkedHashMap<>();
        if (product.getSpecifications() != null && !product.getSpecifications().isBlank()) {
            try {
                specs = objectMapper.readValue(product.getSpecifications(), new TypeReference<>() {});
            } catch (Exception e) {
                log.debug("Could not parse specifications JSON for product {}", product.getId());
            }
        }

        boolean inWishlist = currentUserEmail != null
                && wishlistService.isInWishlist(currentUserEmail, product.getId());

        return ProductData.builder()
                .id(product.getId())
                .name(product.getName())
                .slug(product.getSlug())
                .sku(product.getSku())
                .description(product.getDescription())
                .shortDescription(product.getShortDescription())
                .brandId(product.getBrand() != null ? product.getBrand().getId() : null)
                .brandName(product.getBrand() != null ? product.getBrand().getName() : null)
                .brandSlug(product.getBrand() != null ? product.getBrand().getSlug() : null)
                .categoryId(product.getCategory() != null ? product.getCategory().getId() : null)
                .categoryName(product.getCategory() != null ? product.getCategory().getName() : null)
                .categorySlug(product.getCategory() != null ? product.getCategory().getSlug() : null)
                .regularPrice(product.getRegularPrice())
                .salePrice(product.getSalePrice())
                .effectivePrice(effective)
                .discountPercent(product.getDiscountPercent())
                .formattedPrice(fmt(effective))
                .formattedOriginalPrice(product.getSalePrice() != null ? fmt(product.getRegularPrice()) : null)
                .formattedSavings(savings.compareTo(BigDecimal.ZERO) > 0 ? fmt(savings) : null)
                .mainImageUrl(product.getMainImageUrl())
                .imageList(imageList)
                .specs(specs)
                .ram(product.getRam())
                .storage(product.getStorage())
                .processor(product.getProcessor())
                .screenSize(product.getScreenSize())
                .color(product.getColor())
                .connectivity(product.getConnectivity())
                .weight(product.getWeight())
                .featured(product.isFeatured())
                .active(product.isActive())
                .stockQuantity(stock)
                .availableQuantity(stock)
                .inStock(inStock)
                .lowStock(lowStock)
                .stockStatus(stockStatus)
                .totalRatings(product.getTotalRatings())
                .averageRating(product.getAverageRating())
                .formattedRating(product.getAverageRating() != null
                        ? String.format("%.1f", product.getAverageRating()) : "0.0")
                .viewCount(product.getViewCount())
                .createdAt(product.getCreatedAt() != null ? product.getCreatedAt().format(DATE_FMT) : null)
                .inWishlist(inWishlist)
                .build();
    }

    private String fmt(BigDecimal amount) {
        if (amount == null) return "₹0";
        return "₹" + String.format("%,.0f", amount);
    }
}
