package com.electronicstore.facades.dto;

import lombok.*;

@Data @NoArgsConstructor @AllArgsConstructor @Builder
public class ReviewData {
    private Long id;
    private Long productId;
    private Long customerId;
    private String customerName;
    private String customerInitials;
    private Integer rating;
    private String ratingLabel;
    private String title;
    private String comment;
    private boolean verified;
    private String createdAt;
}
