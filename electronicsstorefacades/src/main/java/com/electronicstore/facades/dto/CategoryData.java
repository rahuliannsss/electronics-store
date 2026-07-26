package com.electronicstore.facades.dto;

import lombok.*;

@Data @NoArgsConstructor @AllArgsConstructor @Builder
public class CategoryData {
    private Long id;
    private String name;
    private String slug;
    private String description;
    private String imageUrl;
    private Long parentCategoryId;
    private String parentCategoryName;
    private boolean active;
    private int sortOrder;
    private long productCount;
}
