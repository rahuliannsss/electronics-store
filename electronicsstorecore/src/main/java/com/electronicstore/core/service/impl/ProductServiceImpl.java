package com.electronicstore.core.service.impl;

import com.electronicstore.core.dao.*;
import com.electronicstore.core.model.*;
import com.electronicstore.core.service.ProductService;
import lombok.RequiredArgsConstructor;
import lombok.extern.slf4j.Slf4j;
import org.springframework.data.domain.Page;
import org.springframework.data.domain.PageRequest;
import org.springframework.data.domain.Pageable;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

import java.math.BigDecimal;
import java.util.List;
import java.util.Optional;

/**
 * ProductServiceImpl — SAP Hybris Service Layer implementation.
 * Contains all business logic for product operations.
 */
@Service("productService")
@RequiredArgsConstructor
@Slf4j
@Transactional(readOnly = true)
public class ProductServiceImpl implements ProductService {

    private final ProductDAO productDAO;
    private final CategoryDAO categoryDAO;
    private final BrandDAO brandDAO;
    private final InventoryDAO inventoryDAO;
    private final ReviewDAO reviewDAO;

    @Override
    public Page<ProductModel> getAllProducts(Pageable pageable) {
        return productDAO.findByActiveTrue(pageable);
    }

    @Override
    public Optional<ProductModel> getProductById(Long id) {
        return productDAO.findById(id);
    }

    @Override
    public Optional<ProductModel> getProductBySlug(String slug) {
        return productDAO.findBySlug(slug);
    }

    @Override
    public Page<ProductModel> getProductsByCategorySlug(String categorySlug, Pageable pageable) {
        return categoryDAO.findBySlug(categorySlug)
            .map(cat -> productDAO.findByCategoryAndActiveTrue(cat, pageable))
            .orElse(Page.empty(pageable));
    }

    @Override
    public Page<ProductModel> getProductsByBrandSlug(String brandSlug, Pageable pageable) {
        return brandDAO.findBySlug(brandSlug)
            .map(brand -> productDAO.findByBrandAndActiveTrue(brand, pageable))
            .orElse(Page.empty(pageable));
    }

    @Override
    public List<ProductModel> getFeaturedProducts(int limit) {
        return productDAO.findTopByViewCount(PageRequest.of(0, limit))
            .stream().limit(limit).toList();
    }

    @Override
    public List<ProductModel> getNewArrivals(int limit) {
        return productDAO.findNewArrivals(PageRequest.of(0, limit));
    }

    @Override
    public Page<ProductModel> getOnSaleProducts(Pageable pageable) {
        return productDAO.findBySalePriceIsNotNullAndActiveTrue(pageable);
    }

    @Override
    public Page<ProductModel> searchProducts(String keyword, Pageable pageable) {
        if (keyword == null || keyword.isBlank()) {
            return productDAO.findByActiveTrue(pageable);
        }
        return productDAO.searchByKeyword(keyword.trim(), pageable);
    }

    @Override
    public List<String> getSearchSuggestions(String prefix, int limit) {
        if (prefix == null || prefix.length() < 2) return List.of();
        return productDAO.findNamesByPrefix(prefix.trim(), PageRequest.of(0, limit));
    }

    @Override
    public Page<ProductModel> filterProducts(Long categoryId, Long brandId, BigDecimal minPrice,
                                              BigDecimal maxPrice, String ram, String storage,
                                              String color, Double minRating, Pageable pageable) {
        return productDAO.filterProducts(categoryId, brandId, minPrice, maxPrice,
            ram, storage, color, minRating, pageable);
    }

    @Override
    public List<ProductModel> getRelatedProducts(Long productId, int limit) {
        return productDAO.findById(productId)
            .map(p -> productDAO.findRelatedProducts(p.getCategory(), productId, PageRequest.of(0, limit)))
            .orElse(List.of());
    }

    @Override
    @Transactional
    public ProductModel saveProduct(ProductModel product) {
        log.info("Saving product: {}", product.getSku());
        // Auto-generate slug from name if not set
        if (product.getSlug() == null || product.getSlug().isBlank()) {
            product.setSlug(generateSlug(product.getName()));
        }
        ProductModel saved = productDAO.save(product);
        // Create inventory record if new product
        if (product.getId() == null) {
            InventoryModel inventory = InventoryModel.builder()
                .product(saved)
                .stockQuantity(0)
                .build();
            inventoryDAO.save(inventory);
        }
        return saved;
    }

    @Override
    @Transactional
    public void deleteProduct(Long id) {
        log.info("Deleting product id: {}", id);
        productDAO.deleteById(id);
    }

    @Override
    @Transactional
    public void incrementViewCount(Long id) {
        productDAO.incrementViewCount(id);
    }

    @Override
    @Transactional
    public void updateAverageRating(Long productId) {
        Double avg = reviewDAO.findAverageRatingByProductId(productId);
        Long count = reviewDAO.countByProductId(productId);
        productDAO.updateRatingStats(productId,
            avg != null ? avg : 0.0,
            count != null ? count.intValue() : 0);
    }

    @Override
    public long getTotalProductCount() {
        return productDAO.count();
    }

    @Override
    public long getOutOfStockCount() {
        return inventoryDAO.findByStockQuantityLessThanEqualAndProductActiveTrue(0).size();
    }

    @Override
    public Long getCategoryIdBySlug(String slug) {
        return categoryDAO.findBySlug(slug).map(CategoryModel::getId).orElse(null);
    }

    @Override
    public Long getBrandIdBySlug(String slug) {
        return brandDAO.findBySlug(slug).map(BrandModel::getId).orElse(null);
    }

    /** Generates a URL-safe slug from a product name */
    private String generateSlug(String name) {
        return name.toLowerCase()
            .replaceAll("[^a-z0-9\\s-]", "")
            .replaceAll("\\s+", "-")
            .replaceAll("-+", "-")
            .replaceAll("^-|-$", "");
    }
}
