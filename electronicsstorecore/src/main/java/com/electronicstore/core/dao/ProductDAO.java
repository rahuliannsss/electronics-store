package com.electronicstore.core.dao;

import com.electronicstore.core.model.BrandModel;
import com.electronicstore.core.model.CategoryModel;
import com.electronicstore.core.model.ProductModel;
import org.springframework.data.domain.Page;
import org.springframework.data.domain.Pageable;
import org.springframework.data.jpa.repository.JpaRepository;
import org.springframework.data.jpa.repository.JpaSpecificationExecutor;
import org.springframework.data.jpa.repository.Modifying;
import org.springframework.data.jpa.repository.Query;
import org.springframework.data.repository.query.Param;
import org.springframework.stereotype.Repository;

import java.math.BigDecimal;
import java.util.List;
import java.util.Optional;

/**
 * ProductDAO — Data Access Object for ProductModel.
 * Extends Spring Data JPA — equivalent to Hybris FlexibleSearch queries.
 * Provides custom JPQL queries for product search and filtering.
 */
@Repository
public interface ProductDAO extends JpaRepository<ProductModel, Long>, JpaSpecificationExecutor<ProductModel> {

    Optional<ProductModel> findBySlug(String slug);

    Optional<ProductModel> findBySku(String sku);

    Page<ProductModel> findByCategoryAndActiveTrue(CategoryModel category, Pageable pageable);

    Page<ProductModel> findByBrandAndActiveTrue(BrandModel brand, Pageable pageable);

    Page<ProductModel> findByFeaturedTrueAndActiveTrue(Pageable pageable);

    Page<ProductModel> findByActiveTrue(Pageable pageable);

    Page<ProductModel> findBySalePriceIsNotNullAndActiveTrue(Pageable pageable);

    Page<ProductModel> findByRegularPriceBetweenAndActiveTrue(BigDecimal min, BigDecimal max, Pageable pageable);

    Long countByCategory(CategoryModel category);

    Long countByCategoryAndActiveTrue(CategoryModel category);

    Long countByBrandAndActiveTrue(BrandModel brand);

    /**
     * Full-text search across product name, SKU, description, and brand name.
     * Equivalent to Hybris FlexibleSearch with LIKE operator on multiple fields.
     */
    @Query("SELECT p FROM ProductModel p WHERE p.active = true AND (" +
           "LOWER(p.name) LIKE LOWER(CONCAT('%', :keyword, '%')) OR " +
           "LOWER(p.sku) LIKE LOWER(CONCAT('%', :keyword, '%')) OR " +
           "LOWER(p.shortDescription) LIKE LOWER(CONCAT('%', :keyword, '%')) OR " +
           "LOWER(p.brand.name) LIKE LOWER(CONCAT('%', :keyword, '%')) OR " +
           "LOWER(p.category.name) LIKE LOWER(CONCAT('%', :keyword, '%')))")
    Page<ProductModel> searchByKeyword(@Param("keyword") String keyword, Pageable pageable);

    /** Get distinct product names matching a prefix for autocomplete */
    @Query("SELECT p.name FROM ProductModel p WHERE p.active = true AND " +
           "LOWER(p.name) LIKE LOWER(CONCAT(:prefix, '%')) ORDER BY p.viewCount DESC")
    List<String> findNamesByPrefix(@Param("prefix") String prefix, Pageable pageable);

    /** Get products ordered by view count (trending/popular) */
    @Query("SELECT p FROM ProductModel p WHERE p.active = true ORDER BY p.viewCount DESC")
    List<ProductModel> findTopByViewCount(Pageable pageable);

    /** Get newest products */
    @Query("SELECT p FROM ProductModel p WHERE p.active = true ORDER BY p.createdAt DESC")
    List<ProductModel> findNewArrivals(Pageable pageable);

    /** Get related products from same category, excluding current product */
    @Query("SELECT p FROM ProductModel p WHERE p.active = true AND p.category = :category AND p.id != :excludeId ORDER BY p.averageRating DESC")
    List<ProductModel> findRelatedProducts(@Param("category") CategoryModel category,
                                           @Param("excludeId") Long excludeId,
                                           Pageable pageable);

    /** Increment view count atomically */
    @Modifying
    @Query("UPDATE ProductModel p SET p.viewCount = p.viewCount + 1 WHERE p.id = :id")
    void incrementViewCount(@Param("id") Long id);

    /** Update average rating and total ratings count */
    @Modifying
    @Query("UPDATE ProductModel p SET p.averageRating = :avgRating, p.totalRatings = :totalRatings WHERE p.id = :id")
    void updateRatingStats(@Param("id") Long id,
                          @Param("avgRating") Double avgRating,
                          @Param("totalRatings") Integer totalRatings);

    /** Advanced filter query */
    @Query("SELECT p FROM ProductModel p WHERE p.active = true " +
           "AND (:categoryId IS NULL OR p.category.id = :categoryId) " +
           "AND (:brandId IS NULL OR p.brand.id = :brandId) " +
           "AND (:minPrice IS NULL OR p.regularPrice >= :minPrice) " +
           "AND (:maxPrice IS NULL OR p.regularPrice <= :maxPrice) " +
           "AND (:ram IS NULL OR p.ram = :ram) " +
           "AND (:storage IS NULL OR p.storage = :storage) " +
           "AND (:color IS NULL OR LOWER(p.color) LIKE LOWER(CONCAT('%',:color,'%'))) " +
           "AND (:minRating IS NULL OR p.averageRating >= :minRating)")
    Page<ProductModel> filterProducts(
        @Param("categoryId") Long categoryId,
        @Param("brandId") Long brandId,
        @Param("minPrice") BigDecimal minPrice,
        @Param("maxPrice") BigDecimal maxPrice,
        @Param("ram") String ram,
        @Param("storage") String storage,
        @Param("color") String color,
        @Param("minRating") Double minRating,
        Pageable pageable);
}
