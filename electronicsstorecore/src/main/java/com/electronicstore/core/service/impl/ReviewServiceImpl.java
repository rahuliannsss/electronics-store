package com.electronicstore.core.service.impl;

import com.electronicstore.core.dao.*;
import com.electronicstore.core.model.*;
import com.electronicstore.core.service.ProductService;
import com.electronicstore.core.service.ReviewService;
import lombok.RequiredArgsConstructor;
import lombok.extern.slf4j.Slf4j;
import org.springframework.data.domain.Page;
import org.springframework.data.domain.Pageable;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

@Service("reviewService")
@RequiredArgsConstructor
@Slf4j
@Transactional
public class ReviewServiceImpl implements ReviewService {

    private final ReviewDAO reviewDAO;
    private final CustomerDAO customerDAO;
    private final ProductDAO productDAO;
    private final ProductService productService;

    @Override
    @Transactional(readOnly = true)
    public Page<ReviewModel> getReviewsByProduct(Long productId, Pageable pageable) {
        ProductModel product = productDAO.findById(productId).orElseThrow();
        return reviewDAO.findByProductAndApprovedTrueOrderByCreatedAtDesc(product, pageable);
    }

    @Override
    public ReviewModel addReview(String email, Long productId, ReviewModel review) {
        CustomerModel customer = customerDAO.findByEmail(email).orElseThrow();
        ProductModel product = productDAO.findById(productId).orElseThrow();

        if (reviewDAO.existsByCustomerAndProduct(customer, product)) {
            throw new IllegalStateException("You have already reviewed this product");
        }

        review.setCustomer(customer);
        review.setProduct(product);
        review.setApproved(true);
        ReviewModel saved = reviewDAO.save(review);

        // Update product average rating
        productService.updateAverageRating(productId);

        log.info("Review added for product {} by {}", productId, email);
        return saved;
    }

    @Override
    @Transactional(readOnly = true)
    public boolean hasReviewed(String email, Long productId) {
        try {
            CustomerModel customer = customerDAO.findByEmail(email).orElse(null);
            ProductModel product = productDAO.findById(productId).orElse(null);
            if (customer == null || product == null) return false;
            return reviewDAO.existsByCustomerAndProduct(customer, product);
        } catch (Exception e) {
            return false;
        }
    }

    @Override
    @Transactional(readOnly = true)
    public Double getAverageRating(Long productId) {
        Double avg = reviewDAO.findAverageRatingByProductId(productId);
        return avg != null ? avg : 0.0;
    }

    @Override
    public void deleteReview(Long reviewId) {
        reviewDAO.deleteById(reviewId);
    }
}
