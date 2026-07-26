package com.electronicstore.facades.dto;

import lombok.*;

@Data @NoArgsConstructor @AllArgsConstructor @Builder
public class AddressData {
    private Long id;
    private String fullName;
    private String phone;
    private String addressLine1;
    private String addressLine2;
    private String city;
    private String state;
    private String pincode;
    private String country;
    private String addressType;
    private boolean isDefault;
    private String formattedAddress;
}
