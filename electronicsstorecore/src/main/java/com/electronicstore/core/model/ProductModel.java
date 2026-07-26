package com.electronicstore.core.model;

import jakarta.persistence.*;
import lombok.*;
import org.hibernate.annotations.CreationTimestamp;
import org.hibernate.annotations.UpdateTimestamp;

import java.math.BigDecimal;
import java.time.LocalDateTime;

/**
 * ProductModel — Hybris Item Type: Product
 * Core product entity with all specifications, pricing, and metadata.
 * Equivalent to SAP Commerce's ProductModel with custom attributes.
 */
@Entity
@Table(name = "products", indexes = {
    @Index(name = "idx_product_slug", columnList = "slug"),
    @Index(name = "idx_product_sku", columnList = "sku"),
    @Index(name = "idx_product_category", columnList = "category_id"),
    @Index(name = "idx_product_brand", columnList = "brand_id"),
    @Index(name = "idx_product_featured", columnList = "featured"),
    @Index(name = "idx_product_active", columnList = "active")
})
@Data
@NoArgsConstructor
@AllArgsConstructor
@Builder
@EqualsAndHashCode(exclude = {"brand", "category"})
@ToString(exclude = {"brand", "category"})
public class ProductModel {

    @Id
    @GeneratedValue(strategy = GenerationType.IDENTITY)
    private Long id;

    @Column(name = "name", nullable = false, length = 300)
    private String name;

    @Column(name = "slug", unique = true, length = 350)
    private String slug;

    @Column(name = "sku", unique = true, nullable = false, length = 100)
    private String sku;

    @Column(name = "description", columnDefinition = "TEXT")
    private String description;

    @Column(name = "short_description", length = 500)
    private String shortDescription;

    @ManyToOne(fetch = FetchType.EAGER)
    @JoinColumn(name = "brand_id", nullable = false)
    private BrandModel brand;

    @ManyToOne(fetch = FetchType.EAGER)
    @JoinColumn(name = "category_id", nullable = false)
    private CategoryModel category;

    @Column(name = "regular_price", nullable = false)
    private BigDecimal regularPrice;

    @Column(name = "sale_price")
    private BigDecimal salePrice;

    @Column(name = "discount_percent")
    private Integer discountPercent;

    @Column(name = "main_image_url", length = 500)
    private String mainImageUrl;

    /** Comma-separated list of additional image URLs */
    @Column(name = "image_urls", columnDefinition = "TEXT")
    private String imageUrls;

    /** JSON string of key-value specification pairs */
    @Column(name = "specifications", columnDefinition = "TEXT")
    private String specifications;

    @Column(name = "ram", length = 50)
    private String ram;

    @Column(name = "storage", length = 50)
    private String storage;

    @Column(name = "processor", length = 200)
    private String processor;

    @Column(name = "screen_size", length = 50)
    private String screenSize;

    @Column(name = "color", length = 100)
    private String color;

    @Column(name = "connectivity", length = 200)
    private String connectivity;

    @Column(name = "weight", length = 50)
    private String weight;

    @Column(name = "featured")
    @Builder.Default
    private boolean featured = false;

    @Column(name = "active")
    @Builder.Default
    private boolean active = true;

    @Column(name = "total_ratings")
    @Builder.Default
    private Integer totalRatings = 0;

    @Column(name = "average_rating")
    @Builder.Default
    private Double averageRating = 0.0;

    @Column(name = "view_count")
    @Builder.Default
    private Long viewCount = 0L;

    @CreationTimestamp
    @Column(name = "created_at", updatable = false)
    private LocalDateTime createdAt;

    @UpdateTimestamp
    @Column(name = "updated_at")
    private LocalDateTime updatedAt;
}
