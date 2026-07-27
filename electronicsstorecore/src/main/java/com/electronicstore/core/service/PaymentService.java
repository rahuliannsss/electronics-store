package com.electronicstore.core.service;

import com.electronicstore.core.model.OrderModel;
import java.math.BigDecimal;
import java.util.Map;

public interface PaymentService {
    
    /**
     * Generates a Razorpay Order ID for a given amount and currency.
     */
    String createRazorpayOrder(BigDecimal amount, String currency) throws Exception;

    /**
     * Verifies the signature of the payment response from Razorpay.
     */
    boolean verifySignature(String orderId, String paymentId, String signature) throws Exception;
}
