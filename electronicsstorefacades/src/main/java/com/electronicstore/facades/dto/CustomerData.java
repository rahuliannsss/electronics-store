package com.electronicstore.facades.dto;

import lombok.*;

@Data @NoArgsConstructor @AllArgsConstructor @Builder
public class CustomerData {
    private Long id;
    private String firstName;
    private String lastName;
    private String fullName;
    private String email;
    private String phone;
    private String role;
    private String profileImageUrl;
    private String dateOfBirth;
    private String gender;
    private boolean active;
    private boolean emailVerified;
    private String createdAt;
    private int orderCount;
    private int wishlistCount;
}
