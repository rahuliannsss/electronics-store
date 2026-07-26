package com.electronicstore.core.dao;

import com.electronicstore.core.model.AddressModel;
import com.electronicstore.core.model.CustomerModel;
import org.springframework.data.jpa.repository.JpaRepository;
import org.springframework.data.jpa.repository.Modifying;
import org.springframework.data.jpa.repository.Query;
import org.springframework.data.repository.query.Param;
import org.springframework.stereotype.Repository;

import java.util.List;
import java.util.Optional;

/**
 * AddressDAO — Data Access Object for AddressModel.
 */
@Repository
public interface AddressDAO extends JpaRepository<AddressModel, Long> {
    List<AddressModel> findByCustomerOrderByIsDefaultDesc(CustomerModel customer);
    Optional<AddressModel> findByCustomerAndIsDefaultTrue(CustomerModel customer);

    @Modifying
    @Query("UPDATE AddressModel a SET a.isDefault = false WHERE a.customer = :customer")
    void clearDefaultAddress(@Param("customer") CustomerModel customer);
}
