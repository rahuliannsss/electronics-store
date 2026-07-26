package com.electronicstore.facades;

import com.electronicstore.core.model.ReviewModel;
import com.electronicstore.core.service.ReviewService;
import com.electronicstore.facades.dto.ReviewData;
import lombok.RequiredArgsConstructor;
import org.springframework.data.domain.Page;
import org.springframework.data.domain.Pageable;
import org.springframework.stereotype.Component;

import java.time.format.DateTimeFormatter;

/**
 * ReviewFacade — converts ReviewModel ↔ ReviewData DTO.
 */
@Component
@RequiredArgsConstructor
public class ReviewFacade {

    private final ReviewService reviewService;
    private static final DateTimeFormatter DTF = DateTimeFormatter.ofPattern("dd MMM yyyy");

    public Page<ReviewData> getReviewsByProduct(Long productId, Pageable pageable) {
        return reviewService.getReviewsByProduct(productId, pageable).map(this::convert);
    }

    public ReviewData addReview(String email, Long productId, int rating, String title, String comment) {
        ReviewModel review = new ReviewModel();
        review.setRating(rating);
        review.setTitle(title);
        review.setComment(comment);
        return convert(reviewService.addReview(email, productId, review));
    }

    public boolean hasReviewed(String email, Long productId) {
        return reviewService.hasReviewed(email, productId);
    }

    public double getAverageRating(Long productId) {
        Double avg = reviewService.getAverageRating(productId);
        return avg != null ? avg : 0.0;
    }

    public void deleteReview(Long reviewId) {
        reviewService.deleteReview(reviewId);
    }

    private ReviewData convert(ReviewModel r) {
        if (r == null) return null;
        String name = r.getCustomer() != null ? r.getCustomer().getFullName() : "Anonymous";
        String initials = name.trim().isEmpty() ? "?" :
                (name.contains(" ")
                        ? ("" + name.charAt(0) + name.charAt(name.indexOf(' ') + 1)).toUpperCase()
                        : name.substring(0, 1).toUpperCase());
        return ReviewData.builder()
                .id(r.getId())
                .productId(r.getProduct() != null ? r.getProduct().getId() : null)
                .customerId(r.getCustomer() != null ? r.getCustomer().getId() : null)
                .customerName(name)
                .customerInitials(initials)
                .rating(r.getRating())
                .ratingLabel(ratingLabel(r.getRating()))
                .title(r.getTitle())
                .comment(r.getComment())
                .verified(r.isVerified())
                .createdAt(r.getCreatedAt() != null ? r.getCreatedAt().format(DTF) : null)
                .build();
    }

    private String ratingLabel(Integer rating) {
        if (rating == null) return "";
        return switch (rating) {
            case 5 -> "Excellent";
            case 4 -> "Very Good";
            case 3 -> "Good";
            case 2 -> "Fair";
            case 1 -> "Poor";
            default -> "";
        };
    }
}
