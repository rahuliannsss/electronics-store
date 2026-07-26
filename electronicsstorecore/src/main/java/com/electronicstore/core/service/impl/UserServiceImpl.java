package com.electronicstore.core.service.impl;

import com.electronicstore.core.dao.AddressDAO;
import com.electronicstore.core.dao.CustomerDAO;
import com.electronicstore.core.model.AddressModel;
import com.electronicstore.core.model.CustomerModel;
import com.electronicstore.core.service.UserService;
import lombok.RequiredArgsConstructor;
import lombok.extern.slf4j.Slf4j;
import org.springframework.data.domain.Page;
import org.springframework.data.domain.Pageable;
import org.springframework.security.crypto.password.PasswordEncoder;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

import java.util.List;
import java.util.Optional;

/**
 * UserServiceImpl — handles customer registration, profile, and address management.
 */
@Service("userService")
@RequiredArgsConstructor
@Slf4j
@Transactional(readOnly = true)
public class UserServiceImpl implements UserService {

    private final CustomerDAO customerDAO;
    private final AddressDAO addressDAO;
    private final PasswordEncoder passwordEncoder;
    private final com.electronicstore.core.service.EmailService emailService;

    @jakarta.annotation.PostConstruct
    @Transactional
    public void initAdminUser() {
        if (!customerDAO.existsByEmail("admin@electronicstore.com")) {
            CustomerModel admin = new CustomerModel();
            admin.setFirstName("Admin");
            admin.setLastName("User");
            admin.setEmail("admin@electronicstore.com");
            admin.setPassword(passwordEncoder.encode("Admin@123"));
            admin.setRole("ROLE_ADMIN");
            admin.setPhone("9000000001");
            admin.setActive(true);
            customerDAO.save(admin);
            log.info("Created default admin user: admin@electronicstore.com");
        } else {
            CustomerModel admin = customerDAO.findByEmail("admin@electronicstore.com").get();
            admin.setPassword(passwordEncoder.encode("Admin@123"));
            admin.setRole("ROLE_ADMIN");
            customerDAO.save(admin);
            log.info("Reset default admin user password: admin@electronicstore.com");
        }
    }

    @Override
    @Transactional
    public CustomerModel registerCustomer(CustomerModel customer, String rawPassword) {
        if (customerDAO.existsByEmail(customer.getEmail())) {
            throw new IllegalStateException("Email already registered: " + customer.getEmail());
        }
        customer.setPassword(passwordEncoder.encode(rawPassword));
        if (customer.getRole() == null || customer.getRole().isBlank()) {
            customer.setRole("ROLE_CUSTOMER");
        }
        customer.setActive(true);
        log.info("Registering new customer: {}", customer.getEmail());
        CustomerModel savedCustomer = customerDAO.save(customer);
        
        // Send email notification to admin
        emailService.sendAdminRegistrationNotification(savedCustomer);
        
        return savedCustomer;
    }

    @Override
    public Optional<CustomerModel> findByEmail(String email) {
        return customerDAO.findByEmail(email);
    }

    @Override
    @Transactional
    public CustomerModel updateProfile(String email, CustomerModel updated) {
        CustomerModel existing = customerDAO.findByEmail(email)
            .orElseThrow(() -> new IllegalArgumentException("Customer not found: " + email));
        existing.setFirstName(updated.getFirstName());
        existing.setLastName(updated.getLastName());
        existing.setPhone(updated.getPhone());
        existing.setDateOfBirth(updated.getDateOfBirth());
        existing.setGender(updated.getGender());
        if (updated.getProfileImageUrl() != null) {
            existing.setProfileImageUrl(updated.getProfileImageUrl());
        }
        log.info("Profile updated for: {}", email);
        return customerDAO.save(existing);
    }

    @Override
    @Transactional
    public boolean changePassword(String email, String oldPassword, String newPassword) {
        CustomerModel customer = customerDAO.findByEmail(email)
            .orElseThrow(() -> new IllegalArgumentException("Customer not found"));
        if (!passwordEncoder.matches(oldPassword, customer.getPassword())) {
            return false;
        }
        customer.setPassword(passwordEncoder.encode(newPassword));
        customerDAO.save(customer);
        log.info("Password changed for: {}", email);
        return true;
    }

    @Override
    public Page<CustomerModel> getAllCustomers(Pageable pageable) {
        return customerDAO.findAllByOrderByCreatedAtDesc(pageable);
    }

    @Override
    public long getTotalCustomerCount() {
        return customerDAO.count();
    }

    @Override
    @Transactional
    public void deactivateCustomer(Long id) {
        customerDAO.findById(id).ifPresent(c -> {
            c.setActive(false);
            customerDAO.save(c);
            log.info("Deactivated customer id: {}", id);
        });
    }

    @Override
    @Transactional
    public void activateCustomer(Long id) {
        customerDAO.findById(id).ifPresent(c -> {
            c.setActive(true);
            customerDAO.save(c);
        });
    }

    @Override
    @Transactional
    public AddressModel addAddress(String email, AddressModel address) {
        CustomerModel customer = customerDAO.findByEmail(email)
            .orElseThrow(() -> new IllegalArgumentException("Customer not found"));
        address.setCustomer(customer);
        // If this is the first address or marked as default, clear others
        List<AddressModel> existing = addressDAO.findByCustomerOrderByIsDefaultDesc(customer);
        if (existing.isEmpty() || address.isDefault()) {
            addressDAO.clearDefaultAddress(customer);
            address.setDefault(true);
        }
        return addressDAO.save(address);
    }

    @Override
    public List<AddressModel> getAddressesByCustomer(String email) {
        return customerDAO.findByEmail(email)
            .map(customer -> addressDAO.findByCustomerOrderByIsDefaultDesc(customer))
            .orElse(List.of());
    }

    @Override
    @Transactional
    public void setDefaultAddress(String email, Long addressId) {
        CustomerModel customer = customerDAO.findByEmail(email)
            .orElseThrow(() -> new IllegalArgumentException("Customer not found"));
        addressDAO.clearDefaultAddress(customer);
        addressDAO.findById(addressId).ifPresent(addr -> {
            addr.setDefault(true);
            addressDAO.save(addr);
        });
    }

    @Override
    public Optional<AddressModel> getAddressById(Long addressId) {
        return addressDAO.findById(addressId);
    }
}
