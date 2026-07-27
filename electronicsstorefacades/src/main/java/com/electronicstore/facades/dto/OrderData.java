package com.electronicstore.facades.dto;

import lombok.*;
import java.math.BigDecimal;
import java.util.List;

/**
 * OrderData — DTO for order display in views.
 */
@Data @NoArgsConstructor @AllArgsConstructor @Builder
public class OrderData {
    private Long id;
    private String orderCode;
    private String customerName;
    private String customerEmail;
    private List<OrderEntryData> entries;
    private String orderStatus;
    private String orderStatusLabel;
    private String paymentStatus;
    private String paymentMethod;
    private String paymentMethodLabel;
    private BigDecimal subtotal;
    private BigDecimal discountAmount;
    private BigDecimal shippingCharges;
    private BigDecimal totalAmount;
    private String formattedTotal;
    private String couponCode;
    private String trackingNumber;
    private String estimatedDelivery;
    private String placedAt;
    private AddressData shippingAddress;
    private boolean cancellable;
    private String razorpayOrderId;
    private String razorpayPaymentId;
    private String razorpaySignature;
}
