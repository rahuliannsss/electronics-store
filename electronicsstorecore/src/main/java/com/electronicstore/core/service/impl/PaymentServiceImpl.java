package com.electronicstore.core.service.impl;

import com.electronicstore.core.service.PaymentService;
import com.razorpay.Order;
import com.razorpay.RazorpayClient;
import com.razorpay.Utils;
import org.springframework.beans.factory.annotation.Value;
import org.springframework.stereotype.Service;
import lombok.extern.slf4j.Slf4j;
import org.json.JSONObject;

import java.math.BigDecimal;

@Service
@Slf4j
public class PaymentServiceImpl implements PaymentService {

    @Value("${razorpay.key.id}")
    private String keyId;

    @Value("${razorpay.key.secret}")
    private String keySecret;

    @Override
    public String createRazorpayOrder(BigDecimal amount, String currency) throws Exception {
        RazorpayClient razorpay = new RazorpayClient(keyId, keySecret);
        
        JSONObject orderRequest = new JSONObject();
        // Razorpay expects amount in subunits (e.g. paisa for INR)
        orderRequest.put("amount", amount.multiply(new BigDecimal(100)).intValue());
        orderRequest.put("currency", currency != null ? currency : "INR");
        orderRequest.put("payment_capture", 1); // auto capture

        Order order = razorpay.orders.create(orderRequest);
        log.info("Created Razorpay Order: {}", order.get("id"));
        
        return order.get("id");
    }

    @Override
    public boolean verifySignature(String orderId, String paymentId, String signature) throws Exception {
        JSONObject options = new JSONObject();
        options.put("razorpay_order_id", orderId);
        options.put("razorpay_payment_id", paymentId);
        options.put("razorpay_signature", signature);
        
        return Utils.verifyPaymentSignature(options, keySecret);
    }
}
