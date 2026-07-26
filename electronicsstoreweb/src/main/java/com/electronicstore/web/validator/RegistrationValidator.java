package com.electronicstore.web.validator;

import com.electronicstore.facades.CustomerFacade;
import lombok.extern.slf4j.Slf4j;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.stereotype.Component;
import org.springframework.validation.Errors;
import org.springframework.validation.Validator;

/**
 * Custom Spring {@link Validator} for the {@link RegistrationForm}.
 * Validates password confirmation match, terms acceptance, and email uniqueness.
 */
@Component
@Slf4j
public class RegistrationValidator implements Validator {

    @Autowired
    private CustomerFacade customerFacade;

    /**
     * Indicates that this validator supports {@link RegistrationForm}.
     *
     * @param clazz the class to check
     * @return true if RegistrationForm.class is assignable from the given class
     */
    @Override
    public boolean supports(Class<?> clazz) {
        return RegistrationForm.class.isAssignableFrom(clazz);
    }

    /**
     * Validates the registration form.
     * Checks:
     * <ul>
     *   <li>Password and confirm-password fields match</li>
     *   <li>Terms and conditions have been accepted</li>
     *   <li>The provided email address is not already registered</li>
     * </ul>
     *
     * @param target the {@link RegistrationForm} to validate
     * @param errors the {@link Errors} object to accumulate validation errors
     */
    @Override
    public void validate(Object target, Errors errors) {
        RegistrationForm form = (RegistrationForm) target;

        // Validate password confirmation
        if (form.getPassword() != null && form.getConfirmPassword() != null
                && !form.getPassword().equals(form.getConfirmPassword())) {
            errors.rejectValue("confirmPassword",
                "registration.password.mismatch",
                "Passwords do not match.");
        }

        // Validate terms agreement
        if (!form.isAgreeTerms()) {
            errors.rejectValue("agreeTerms",
                "registration.terms.required",
                "You must agree to the terms and conditions.");
        }

        // Validate email uniqueness
        if (form.getEmail() != null && !form.getEmail().isBlank()) {
            try {
                if (customerFacade.findByEmail(form.getEmail()).isPresent()) {
                    errors.rejectValue("email",
                        "registration.email.exists",
                        "An account with this email already exists.");
                }
            } catch (Exception e) {
                log.debug("Error checking email uniqueness for '{}': {}", form.getEmail(), e.getMessage());
            }
        }
    }
}
