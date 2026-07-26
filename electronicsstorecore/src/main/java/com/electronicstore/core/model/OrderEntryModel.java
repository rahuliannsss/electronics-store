package com.electronicstore.core.model;

import jakarta.persistence.*;
import lombok.*;

import java.math.BigDecimal;

/**
 * OrderEntryModel — Hybris Item Type: OrderEntry
 * A single line item within an order. Snapshots the product details
 * at time of purchase (name, image, price) for historical accuracy.
 */
@Entity
@Table(name = "order_entries")
@Data
@NoArgsConstructor
@AllArgsConstructor
@Builder
@EqualsAndHashCode(exclude = {"order", "product"})
@ToString(exclude = {"order", "product"})
public class OrderEntryModel {

    @Id
    @GeneratedValue(strategy = GenerationType.IDENTITY)
    private Long id;

    @ManyToOne(fetch = FetchType.LAZY)
    @JoinColumn(name = "order_id", nullable = false)
    private OrderModel order;

    /** Nullable: product may be deleted but order entry must remain */
    @ManyToOne(fetch = FetchType.EAGER)
    @JoinColumn(name = "product_id")
    private ProductModel product;

    @Column(name = "quantity", nullable = false)
    private Integer quantity;

    @Column(name = "unit_price")
    private BigDecimal unitPrice;

    @Column(name = "total_price")
    private BigDecimal totalPrice;

    /** Snapshot of product name at time of order */
    @Column(name = "product_name", length = 300)
    private String productName;

    /** Snapshot of product image URL at time of order */
    @Column(name = "product_image_url", length = 500)
    private String productImageUrl;
}
