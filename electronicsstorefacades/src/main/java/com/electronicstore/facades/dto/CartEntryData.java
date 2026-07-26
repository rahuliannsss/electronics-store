package com.electronicstore.facades.dto;

import lombok.*;
import java.math.BigDecimal;

/**
 * CartEntryData — DTO for a single cart line item.
 */
@Data @NoArgsConstructor @AllArgsConstructor @Builder
public class CartEntryData {
    private Long entryId;
    private Long productId;
    private String productName;
    private String productSlug;
    private String productImageUrl;
    private String brandName;
    private Integer quantity;
    private BigDecimal unitPrice;
    private BigDecimal totalPrice;
    private String formattedUnitPrice;
    private String formattedTotal;
    private boolean inStock;
    private int availableStock;
}
