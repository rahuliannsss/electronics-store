package com.electronicstore.web.validator;

import jakarta.validation.constraints.*;
import lombok.Data;
import lombok.NoArgsConstructor;
import lombok.AllArgsConstructor;

/**
 * Form backing object for new user registration.
 * Provides JSR-380 bean validation constraints for all registration fields.
 */
@Data
@NoArgsConstructor
@AllArgsConstructor
public class RegistrationForm {

    /** First name of the registering customer. */
    @NotBlank(message = "{registration.firstName.required}")
    @Size(max = 50, message = "{registration.firstName.maxLength}")
    private String firstName;

    /** Last name of the registering customer. */
    @NotBlank(message = "{registration.lastName.required}")
    @Size(max = 50, message = "{registration.lastName.maxLength}")
    private String lastName;

    /** Email address used as the login username. Must be unique. */
    @NotBlank(message = "{registration.email.required}")
    @Email(message = "{registration.email.invalid}")
    @Size(max = 100, message = "{registration.email.maxLength}")
    private String email;

    /** Account password. Must be at least 8 characters. */
    @NotBlank(message = "{registration.password.required}")
    @Size(min = 8, max = 100, message = "{registration.password.size}")
    private String password;

    /** Password confirmation. Must match the password field. */
    @NotBlank(message = "{registration.confirmPassword.required}")
    private String confirmPassword;

    /** Mobile phone number. Must be exactly 10 digits. */
    @Pattern(regexp = "^[0-9]{10}$", message = "{registration.phone.invalid}")
    private String phone;

    /** Indicates whether the customer has agreed to the terms and conditions. */
    private boolean agreeTerms;
}
