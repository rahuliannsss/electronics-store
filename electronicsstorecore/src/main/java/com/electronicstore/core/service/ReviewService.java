package com.electronicstore.core.service;

import com.electronicstore.core.model.ReviewModel;
import org.springframework.data.domain.Page;
import org.springframework.data.domain.Pageable;

/** ReviewService — product review operations. */
public interface ReviewService {
    Page<ReviewModel> getReviewsByProduct(Long productId, Pageable pageable);
    ReviewModel addReview(String email, Long productId, ReviewModel review);
    boolean hasReviewed(String email, Long productId);
    Double getAverageRating(Long productId);
    void deleteReview(Long reviewId);
}
