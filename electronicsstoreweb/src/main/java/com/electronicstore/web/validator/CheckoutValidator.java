package com.electronicstore.web.validator;

import org.springframework.stereotype.Component;
import org.springframework.validation.Errors;
import org.springframework.validation.Validator;

import java.util.Set;

/**
 * Custom Spring {@link Validator} for the {@link CheckoutForm}.
 * Validates that a delivery address is selected and that the payment method
 * is one of the accepted values.
 */
@Component
public class CheckoutValidator implements Validator {

    /** The set of accepted payment method identifiers. */
    private static final Set<String> VALID_PAYMENT_METHODS =
        Set.of("COD", "CREDIT_CARD", "DEBIT_CARD", "UPI", "NET_BANKING");

    /**
     * Indicates that this validator supports {@link CheckoutForm}.
     *
     * @param clazz the class to check
     * @return true if CheckoutForm is assignable from the given class
     */
    @Override
    public boolean supports(Class<?> clazz) {
        return CheckoutForm.class.isAssignableFrom(clazz);
    }

    /**
     * Validates the checkout form.
     * Checks that an address has been selected and that the payment method
     * is one of: COD, CREDIT_CARD, DEBIT_CARD, UPI, NET_BANKING.
     *
     * @param target the {@link CheckoutForm} to validate
     * @param errors the {@link Errors} object to record validation failures
     */
    @Override
    public void validate(Object target, Errors errors) {
        CheckoutForm form = (CheckoutForm) target;

        if (form.getAddressId() == null) {
            errors.rejectValue("addressId",
                "checkout.address.required",
                "Please select a delivery address.");
        }

        if (form.getPaymentMethod() == null || form.getPaymentMethod().isBlank()) {
            errors.rejectValue("paymentMethod",
                "checkout.paymentMethod.required",
                "Please select a payment method.");
        } else if (!VALID_PAYMENT_METHODS.contains(form.getPaymentMethod().toUpperCase())) {
            errors.rejectValue("paymentMethod",
                "checkout.paymentMethod.invalid",
                "Invalid payment method selected.");
        }
    }
}
