package com.electronicstore.core.service;

import com.electronicstore.core.model.OrderModel;
import org.springframework.data.domain.Page;
import org.springframework.data.domain.Pageable;
import java.math.BigDecimal;
import java.util.List;
import java.util.Optional;

/** OrderService — order management operations. */
public interface OrderService {
    OrderModel placeOrder(String email, Long addressId, String paymentMethod, String couponCode);
    Optional<OrderModel> getOrderByCode(String orderCode);
    Page<OrderModel> getOrdersByCustomerEmail(String email, Pageable pageable);
    Page<OrderModel> getAllOrders(Pageable pageable);
    OrderModel updateOrderStatus(String orderCode, String newStatus);
    OrderModel updatePaymentDetails(String orderCode, String razorpayOrderId, String razorpayPaymentId, String razorpaySignature, String paymentStatus);
    OrderModel cancelOrder(String orderCode);
    String generateOrderCode();
    BigDecimal getTotalRevenue();
    BigDecimal getTodayRevenue();
    long getOrderCountByStatus(String status);
    long getTotalOrderCount();
    List<OrderModel> getRecentOrders(int limit);
}
