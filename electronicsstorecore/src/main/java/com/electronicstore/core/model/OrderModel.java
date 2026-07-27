package com.electronicstore.core.model;

import jakarta.persistence.*;
import lombok.*;
import org.hibernate.annotations.CreationTimestamp;
import org.hibernate.annotations.UpdateTimestamp;

import java.math.BigDecimal;
import java.time.LocalDate;
import java.time.LocalDateTime;
import java.util.ArrayList;
import java.util.List;

/**
 * OrderModel — Hybris Item Type: Order
 * Represents a placed customer order with full payment and shipping details.
 * Equivalent to SAP Commerce's AbstractOrderModel → Order subtype.
 */
@Entity
@Table(name = "orders", indexes = {
    @Index(name = "idx_order_code", columnList = "order_code"),
    @Index(name = "idx_order_customer", columnList = "customer_id"),
    @Index(name = "idx_order_status", columnList = "order_status"),
    @Index(name = "idx_order_placed", columnList = "placed_at")
})
@Data
@NoArgsConstructor
@AllArgsConstructor
@Builder
@EqualsAndHashCode(exclude = {"customer", "orderEntries", "shippingAddress", "billingAddress"})
@ToString(exclude = {"customer", "orderEntries", "shippingAddress", "billingAddress"})
public class OrderModel {

    @Id
    @GeneratedValue(strategy = GenerationType.IDENTITY)
    private Long id;

    @Column(name = "order_code", unique = true, nullable = false, length = 50)
    private String orderCode;

    @ManyToOne(fetch = FetchType.LAZY)
    @JoinColumn(name = "customer_id")
    private CustomerModel customer;

    @ManyToOne(fetch = FetchType.EAGER)
    @JoinColumn(name = "shipping_address_id")
    private AddressModel shippingAddress;

    @ManyToOne(fetch = FetchType.EAGER)
    @JoinColumn(name = "billing_address_id")
    private AddressModel billingAddress;

    @OneToMany(mappedBy = "order", cascade = CascadeType.ALL, orphanRemoval = true, fetch = FetchType.EAGER)
    @Builder.Default
    private List<OrderEntryModel> orderEntries = new ArrayList<>();

    /** PENDING | CONFIRMED | PROCESSING | SHIPPED | DELIVERED | CANCELLED | RETURNED */
    @Column(name = "order_status", length = 50)
    @Builder.Default
    private String orderStatus = "PENDING";

    /** PENDING | PAID | FAILED | REFUNDED */
    @Column(name = "payment_status", length = 50)
    @Builder.Default
    private String paymentStatus = "PENDING";

    /** COD | CREDIT_CARD | DEBIT_CARD | UPI | NET_BANKING */
    @Column(name = "payment_method", length = 50)
    private String paymentMethod;

    @Column(name = "subtotal")
    private BigDecimal subtotal;

    @Column(name = "discount_amount")
    @Builder.Default
    private BigDecimal discountAmount = BigDecimal.ZERO;

    @Column(name = "shipping_charges")
    @Builder.Default
    private BigDecimal shippingCharges = BigDecimal.ZERO;

    @Column(name = "total_amount", nullable = false)
    private BigDecimal totalAmount;

    @Column(name = "coupon_code", length = 50)
    private String couponCode;

    @Column(name = "tracking_number", length = 100)
    private String trackingNumber;

    @Column(name = "estimated_delivery")
    private LocalDate estimatedDelivery;

    @CreationTimestamp
    @Column(name = "placed_at", updatable = false)
    private LocalDateTime placedAt;

    @UpdateTimestamp
    @Column(name = "updated_at")
    private LocalDateTime updatedAt;

    @Column(name = "razorpay_order_id")
    private String razorpayOrderId;

    @Column(name = "razorpay_payment_id")
    private String razorpayPaymentId;

    @Column(name = "razorpay_signature")
    private String razorpaySignature;

    /** Returns true if this order can still be cancelled */
    @Transient
    public boolean isCancellable() {
        return "PENDING".equals(orderStatus) || "CONFIRMED".equals(orderStatus);
    }
}
