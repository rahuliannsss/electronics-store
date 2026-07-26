package com.electronicstore.facades.dto;

import lombok.AllArgsConstructor;
import lombok.Builder;
import lombok.Data;
import lombok.NoArgsConstructor;

import java.math.BigDecimal;

/**
 * ProductData — SAP Hybris DTO (Data Transfer Object) pattern.
 * Carries product data between the Facade layer and Web controllers.
 * Decouples the web layer from the persistence model.
 */
@Data
@NoArgsConstructor
@AllArgsConstructor
@Builder
public class ProductData {
    private Long id;
    private String name;
    private String slug;
    private String sku;
    private String description;
    private String shortDescription;

    // Brand & Category
    private Long brandId;
    private String brandName;
    private String brandSlug;
    private Long categoryId;
    private String categoryName;
    private String categorySlug;

    // Pricing
    private BigDecimal regularPrice;
    private BigDecimal salePrice;
    private BigDecimal effectivePrice; // salePrice if set, else regularPrice
    private Integer discountPercent;
    private String formattedPrice;
    private String formattedOriginalPrice;
    private String formattedSavings;

    // Images
    private String mainImageUrl;
    private java.util.List<String> imageList; // parsed from comma-separated

    // Specifications
    private java.util.Map<String, String> specs; // parsed from JSON string
    private String ram;
    private String storage;
    private String processor;
    private String screenSize;
    private String color;
    private String connectivity;
    private String weight;

    // Status & Inventory
    private boolean featured;
    private boolean active;
    private Integer stockQuantity;
    private boolean inStock;
    private boolean lowStock;
    private int availableQuantity;
    private String stockStatus; // "IN_STOCK", "LOW_STOCK", "OUT_OF_STOCK"

    // Reviews
    private Integer totalRatings;
    private Double averageRating;
    private String formattedRating;
    private java.util.List<Integer> ratingDistribution; // [5star%, 4star%, 3star%, 2star%, 1star%]

    // Metadata
    private Long viewCount;
    private String createdAt;

    // Wishlist status (user-specific)
    private boolean inWishlist;
}
