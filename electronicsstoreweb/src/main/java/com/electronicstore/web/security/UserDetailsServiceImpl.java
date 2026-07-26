package com.electronicstore.web.security;

import com.electronicstore.core.dao.CustomerDAO;
import com.electronicstore.core.model.CustomerModel;
import lombok.extern.slf4j.Slf4j;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.security.core.GrantedAuthority;
import org.springframework.security.core.authority.SimpleGrantedAuthority;
import org.springframework.security.core.userdetails.User;
import org.springframework.security.core.userdetails.UserDetails;
import org.springframework.security.core.userdetails.UserDetailsService;
import org.springframework.security.core.userdetails.UsernameNotFoundException;
import org.springframework.stereotype.Service;

import java.util.ArrayList;
import java.util.List;

/**
 * Spring Security {@link UserDetailsService} implementation for the Electronics Store.
 * <p>
 * Loads user credentials and granted authorities from the database via {@link CustomerDAO}.
 * The login username is the customer's e-mail address.  Role hierarchy is additive:
 * <ul>
 *   <li>ADMIN  → ROLE_ADMIN, ROLE_MANAGER, ROLE_CUSTOMER</li>
 *   <li>MANAGER → ROLE_MANAGER, ROLE_CUSTOMER</li>
 *   <li>CUSTOMER (default) → ROLE_CUSTOMER</li>
 * </ul>
 * Account-locking and the disabled flag are driven by the {@link CustomerModel#isActive()} flag.
 * </p>
 */
@Service
@Slf4j
public class UserDetailsServiceImpl implements UserDetailsService {

    /** DAO used to fetch customer records from the persistence layer. */
    @Autowired
    private CustomerDAO customerDAO;

    /**
     * Loads a {@link UserDetails} object for the given e-mail address.
     * <p>
     * Called automatically by Spring Security during the authentication process.
     * The method delegates to {@link CustomerDAO#findByEmail(String)} and maps
     * the returned {@link Customer} entity to a Spring Security {@link User}.
     * </p>
     *
     * @param email the e-mail address used as the login username
     * @return a fully populated {@link UserDetails} instance including password hash
     *         and granted authorities
     * @throws UsernameNotFoundException if no {@link Customer} record exists for
     *                                   the supplied e-mail address
     */
    @Override
    public UserDetails loadUserByUsername(String email) throws UsernameNotFoundException {
        log.debug("Attempting to load user by email: {}", email);

        CustomerModel customer = customerDAO.findByEmail(email)
                .orElseThrow(() -> {
                    log.warn("No user found with email: {}", email);
                    return new UsernameNotFoundException("No user found with email: " + email);
                });

        List<GrantedAuthority> authorities = resolveAuthorities(customer.getRole());
        log.debug("Successfully loaded user '{}' with role '{}'", email, customer.getRole());

        return User.builder()
                .username(customer.getEmail())
                .password(customer.getPassword())
                .authorities(authorities)
                .accountExpired(false)
                .accountLocked(!customer.isActive())
                .credentialsExpired(false)
                .disabled(!customer.isActive())
                .build();
    }

    /**
     * Converts the role string stored in the database into a list of Spring Security
     * {@link GrantedAuthority} objects using an additive hierarchy.
     * <p>
     * If {@code role} is {@code null} the method falls back to {@code ROLE_CUSTOMER}.
     * Comparison is case-insensitive.
     * </p>
     *
     * @param role the role string as stored in the database (e.g. "ADMIN", "MANAGER",
     *             "CUSTOMER")
     * @return a mutable list of {@link GrantedAuthority} objects; never {@code null}
     */
    private List<GrantedAuthority> resolveAuthorities(String role) {
        List<GrantedAuthority> authorities = new ArrayList<>();

        if (role == null) {
            log.debug("Customer has no role assigned – defaulting to ROLE_CUSTOMER");
            authorities.add(new SimpleGrantedAuthority("ROLE_CUSTOMER"));
            return authorities;
        }

        String normalizedRole = role.toUpperCase().replace("ROLE_", "");
        switch (normalizedRole) {
            case "ADMIN" -> {
                authorities.add(new SimpleGrantedAuthority("ROLE_ADMIN"));
                authorities.add(new SimpleGrantedAuthority("ROLE_MANAGER"));
                authorities.add(new SimpleGrantedAuthority("ROLE_CUSTOMER"));
            }
            case "MANAGER" -> {
                authorities.add(new SimpleGrantedAuthority("ROLE_MANAGER"));
                authorities.add(new SimpleGrantedAuthority("ROLE_CUSTOMER"));
            }
            case "CUSTOMER" -> {
                authorities.add(new SimpleGrantedAuthority("ROLE_CUSTOMER"));
            }
            default -> {
                log.debug("Unrecognised role '{}' – defaulting to ROLE_CUSTOMER", role);
                authorities.add(new SimpleGrantedAuthority("ROLE_CUSTOMER"));
            }
        }

        return authorities;
    }
}
