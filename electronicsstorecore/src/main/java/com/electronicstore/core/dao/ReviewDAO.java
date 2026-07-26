package com.electronicstore.core.dao;

import com.electronicstore.core.model.CustomerModel;
import com.electronicstore.core.model.ProductModel;
import com.electronicstore.core.model.ReviewModel;
import org.springframework.data.domain.Page;
import org.springframework.data.domain.Pageable;
import org.springframework.data.jpa.repository.JpaRepository;
import org.springframework.data.jpa.repository.Query;
import org.springframework.data.repository.query.Param;
import org.springframework.stereotype.Repository;

import java.util.Optional;

/**
 * ReviewDAO — Data Access Object for ReviewModel.
 */
@Repository
public interface ReviewDAO extends JpaRepository<ReviewModel, Long> {
    Page<ReviewModel> findByProductAndApprovedTrueOrderByCreatedAtDesc(ProductModel product, Pageable pageable);
    boolean existsByCustomerAndProduct(CustomerModel customer, ProductModel product);
    Optional<ReviewModel> findByCustomerAndProduct(CustomerModel customer, ProductModel product);
    Long countByProductAndApprovedTrue(ProductModel product);

    @Query("SELECT AVG(r.rating) FROM ReviewModel r WHERE r.product.id = :productId AND r.approved = true")
    Double findAverageRatingByProductId(@Param("productId") Long productId);

    @Query("SELECT COUNT(r) FROM ReviewModel r WHERE r.product.id = :productId AND r.approved = true")
    Long countByProductId(@Param("productId") Long productId);
}
