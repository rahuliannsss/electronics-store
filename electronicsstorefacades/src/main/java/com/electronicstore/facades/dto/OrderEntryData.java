package com.electronicstore.facades.dto;

import lombok.*;
import java.math.BigDecimal;

@Data @NoArgsConstructor @AllArgsConstructor @Builder
public class OrderEntryData {
    private Long id;
    private Long productId;
    private String productName;
    private String productImageUrl;
    private String productSlug;
    private Integer quantity;
    private BigDecimal unitPrice;
    private BigDecimal totalPrice;
    private String formattedUnitPrice;
    private String formattedTotal;
}
