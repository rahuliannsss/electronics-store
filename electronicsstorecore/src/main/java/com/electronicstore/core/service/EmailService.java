package com.electronicstore.core.service;

import com.electronicstore.core.model.CustomerModel;

/**
 * Service for sending email notifications.
 */
public interface EmailService {

    /**
     * Sends an email notification to the administrator when a new customer registers.
     *
     * @param newCustomer the newly registered customer
     */
    void sendAdminRegistrationNotification(CustomerModel newCustomer);
}
