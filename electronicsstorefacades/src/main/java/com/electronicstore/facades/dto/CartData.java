package com.electronicstore.facades.dto;

import lombok.*;
import java.math.BigDecimal;
import java.util.List;

/**
 * CartData — DTO for shopping cart display in views.
 */
@Data @NoArgsConstructor @AllArgsConstructor @Builder
public class CartData {
    private Long id;
    private List<CartEntryData> entries;
    private int totalItems;
    private BigDecimal subtotal;
    private BigDecimal discountAmount;
    private BigDecimal shippingCharges;
    private BigDecimal total;
    private String couponCode;
    private String formattedSubtotal;
    private String formattedDiscount;
    private String formattedShipping;
    private String formattedTotal;
    private String formattedSavings;
    private boolean freeShipping;
    private boolean isEmpty;

    /** Alias for CartController compatibility. */
    public BigDecimal getTotalPrice() { return total; }
}
