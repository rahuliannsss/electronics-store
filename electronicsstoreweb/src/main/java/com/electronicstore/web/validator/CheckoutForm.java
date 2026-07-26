package com.electronicstore.web.validator;

import jakarta.validation.constraints.NotBlank;
import jakarta.validation.constraints.NotNull;
import lombok.Data;
import lombok.NoArgsConstructor;
import lombok.AllArgsConstructor;

/**
 * Form backing object for the checkout page.
 * Captures the selected address, payment method, and optional coupon code.
 */
@Data
@NoArgsConstructor
@AllArgsConstructor
public class CheckoutForm {

    /** The ID of the delivery address selected by the customer. */
    @NotNull(message = "{checkout.address.required}")
    private Long addressId;

    /** The selected payment method (e.g., COD, CREDIT_CARD, UPI). */
    @NotBlank(message = "{checkout.paymentMethod.required}")
    private String paymentMethod;

    /** An optional coupon or promo code to apply to the order. */
    private String couponCode;
}
