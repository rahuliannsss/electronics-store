package com.electronicstore.facades;

import com.electronicstore.core.model.CustomerModel;
import com.electronicstore.core.model.AddressModel;
import com.electronicstore.core.service.UserService;
import com.electronicstore.facades.dto.AddressData;
import com.electronicstore.facades.dto.CustomerData;
import lombok.RequiredArgsConstructor;
import org.springframework.data.domain.Page;
import org.springframework.data.domain.Pageable;
import org.springframework.stereotype.Component;

import java.time.format.DateTimeFormatter;
import java.util.List;
import java.util.Optional;
import java.util.stream.Collectors;

/**
 * CustomerFacade — converts CustomerModel ↔ CustomerData DTO.
 */
@Component
@RequiredArgsConstructor
public class CustomerFacade {

    private final UserService userService;
    private static final DateTimeFormatter DTF = DateTimeFormatter.ofPattern("dd MMM yyyy");

    public CustomerData registerCustomer(String firstName, String lastName, String email,
                                         String phone, String rawPassword) {
        CustomerModel c = new CustomerModel();
        c.setFirstName(firstName);
        c.setLastName(lastName);
        c.setEmail(email);
        c.setPhone(phone);
        return convert(userService.registerCustomer(c, rawPassword));
    }

    public Optional<CustomerData> findByEmail(String email) {
        return userService.findByEmail(email).map(this::convert);
    }

    public Page<CustomerData> getAllCustomers(Pageable pageable) {
        return userService.getAllCustomers(pageable).map(this::convert);
    }

    public long getTotalCustomerCount() {
        return userService.getTotalCustomerCount();
    }

    public CustomerData updateProfile(String email, CustomerModel updated) {
        return convert(userService.updateProfile(email, updated));
    }

    public boolean changePassword(String email, String oldPwd, String newPwd) {
        return userService.changePassword(email, oldPwd, newPwd);
    }

    public void deactivateCustomer(Long id) { userService.deactivateCustomer(id); }
    public void activateCustomer(Long id)   { userService.activateCustomer(id); }

    public AddressData addAddress(String email, AddressData data) {
        AddressModel address = new AddressModel();
        address.setFullName(data.getFullName());
        address.setPhone(data.getPhone());
        address.setAddressLine1(data.getAddressLine1());
        address.setAddressLine2(data.getAddressLine2());
        address.setCity(data.getCity());
        address.setState(data.getState());
        address.setPincode(data.getPincode());
        address.setCountry(data.getCountry());
        address.setAddressType(data.getAddressType());
        
        AddressModel saved = userService.addAddress(email, address);
        return convertAddress(saved);
    }

    public List<AddressData> getAddresses(String email) {
        return userService.getAddressesByCustomer(email).stream()
                .map(this::convertAddress).collect(Collectors.toList());
    }

    public void setDefaultAddress(String email, Long addressId) {
        userService.setDefaultAddress(email, addressId);
    }

    // ── Converters ─────────────────────────────────────────────────────────────

    public CustomerData convert(CustomerModel c) {
        if (c == null) return null;
        return CustomerData.builder()
                .id(c.getId())
                .firstName(c.getFirstName())
                .lastName(c.getLastName())
                .fullName(c.getFullName())
                .email(c.getEmail())
                .phone(c.getPhone())
                .role(c.getRole())
                .profileImageUrl(c.getProfileImageUrl())
                .dateOfBirth(c.getDateOfBirth() != null ? c.getDateOfBirth().toString() : null)
                .gender(c.getGender())
                .active(c.isActive())
                .emailVerified(c.isEmailVerified())
                .createdAt(c.getCreatedAt() != null ? c.getCreatedAt().format(DTF) : null)
                .build();
    }

    public AddressData convertAddress(AddressModel a) {
        if (a == null) return null;
        return AddressData.builder()
                .id(a.getId())
                .fullName(a.getFullName())
                .phone(a.getPhone())
                .addressLine1(a.getAddressLine1())
                .addressLine2(a.getAddressLine2())
                .city(a.getCity())
                .state(a.getState())
                .pincode(a.getPincode())
                .country(a.getCountry())
                .addressType(a.getAddressType())
                .isDefault(a.isDefault())
                .formattedAddress(a.getFormattedAddress())
                .build();
    }
}
