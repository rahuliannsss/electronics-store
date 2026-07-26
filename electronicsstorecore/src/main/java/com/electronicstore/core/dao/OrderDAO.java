package com.electronicstore.core.dao;

import com.electronicstore.core.model.CustomerModel;
import com.electronicstore.core.model.OrderModel;
import org.springframework.data.domain.Page;
import org.springframework.data.domain.Pageable;
import org.springframework.data.jpa.repository.JpaRepository;
import org.springframework.data.jpa.repository.Query;
import org.springframework.data.repository.query.Param;
import org.springframework.stereotype.Repository;

import java.math.BigDecimal;
import java.time.LocalDateTime;
import java.util.List;
import java.util.Optional;

/**
 * OrderDAO — Data Access Object for OrderModel.
 */
@Repository
public interface OrderDAO extends JpaRepository<OrderModel, Long> {
    Optional<OrderModel> findByOrderCode(String orderCode);
    Page<OrderModel> findByCustomerOrderByPlacedAtDesc(CustomerModel customer, Pageable pageable);
    List<OrderModel> findByCustomerOrderByPlacedAtDesc(CustomerModel customer);
    Page<OrderModel> findByOrderStatus(String status, Pageable pageable);
    Page<OrderModel> findAllByOrderByPlacedAtDesc(Pageable pageable);
    Long countByOrderStatus(String status);
    Long countByPlacedAtAfter(LocalDateTime date);

    @Query("SELECT SUM(o.totalAmount) FROM OrderModel o WHERE o.paymentStatus = 'PAID'")
    BigDecimal sumTotalRevenue();

    @Query("SELECT SUM(o.totalAmount) FROM OrderModel o WHERE o.paymentStatus = 'PAID' AND o.placedAt >= :since")
    BigDecimal sumRevenueAfter(@Param("since") LocalDateTime since);

    @Query("SELECT o FROM OrderModel o ORDER BY o.placedAt DESC")
    List<OrderModel> findRecentOrders(Pageable pageable);
}
