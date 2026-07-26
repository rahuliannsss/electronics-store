package com.electronicstore.core.service;

import com.electronicstore.core.model.ProductModel;
import org.springframework.data.domain.Page;
import org.springframework.data.domain.Pageable;

import java.math.BigDecimal;
import java.util.List;
import java.util.Optional;

/**
 * ProductService — SAP Hybris Service Layer interface.
 * Defines business operations for product management.
 * Implementations must use @Transactional appropriately.
 */
public interface ProductService {
    Page<ProductModel> getAllProducts(Pageable pageable);
    Optional<ProductModel> getProductById(Long id);
    Optional<ProductModel> getProductBySlug(String slug);
    Page<ProductModel> getProductsByCategorySlug(String categorySlug, Pageable pageable);
    Page<ProductModel> getProductsByBrandSlug(String brandSlug, Pageable pageable);
    List<ProductModel> getFeaturedProducts(int limit);
    List<ProductModel> getNewArrivals(int limit);
    Page<ProductModel> getOnSaleProducts(Pageable pageable);
    Page<ProductModel> searchProducts(String keyword, Pageable pageable);
    List<String> getSearchSuggestions(String prefix, int limit);
    Page<ProductModel> filterProducts(Long categoryId, Long brandId, BigDecimal minPrice, BigDecimal maxPrice,
                                      String ram, String storage, String color, Double minRating, Pageable pageable);
    List<ProductModel> getRelatedProducts(Long productId, int limit);
    ProductModel saveProduct(ProductModel product);
    void deleteProduct(Long id);
    void incrementViewCount(Long id);
    void updateAverageRating(Long productId);
    long getTotalProductCount();
    long getOutOfStockCount();
    Long getCategoryIdBySlug(String slug);
    Long getBrandIdBySlug(String slug);
}
