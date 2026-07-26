package com.electronicstore.core.service;

import com.electronicstore.core.model.AddressModel;
import com.electronicstore.core.model.CustomerModel;
import org.springframework.data.domain.Page;
import org.springframework.data.domain.Pageable;
import java.util.List;
import java.util.Optional;

/** UserService — Customer and address management operations. */
public interface UserService {
    CustomerModel registerCustomer(CustomerModel customer, String rawPassword);
    Optional<CustomerModel> findByEmail(String email);
    CustomerModel updateProfile(String email, CustomerModel updated);
    boolean changePassword(String email, String oldPassword, String newPassword);
    Page<CustomerModel> getAllCustomers(Pageable pageable);
    long getTotalCustomerCount();
    void deactivateCustomer(Long id);
    void activateCustomer(Long id);
    AddressModel addAddress(String email, AddressModel address);
    List<AddressModel> getAddressesByCustomer(String email);
    void setDefaultAddress(String email, Long addressId);
    Optional<AddressModel> getAddressById(Long addressId);
}
