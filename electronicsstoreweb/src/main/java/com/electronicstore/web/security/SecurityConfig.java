package com.electronicstore.web.security;

import lombok.extern.slf4j.Slf4j;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.context.annotation.Bean;
import org.springframework.context.annotation.Configuration;
import org.springframework.security.authentication.AuthenticationManager;
import org.springframework.security.authentication.dao.DaoAuthenticationProvider;
import org.springframework.security.config.annotation.authentication.configuration.AuthenticationConfiguration;
import org.springframework.security.config.annotation.method.configuration.EnableMethodSecurity;
import org.springframework.security.config.annotation.web.builders.HttpSecurity;
import org.springframework.security.config.annotation.web.configuration.EnableWebSecurity;
import org.springframework.security.config.http.SessionCreationPolicy;
import org.springframework.security.crypto.bcrypt.BCryptPasswordEncoder;
import org.springframework.security.web.SecurityFilterChain;
import org.springframework.security.web.csrf.CsrfTokenRequestAttributeHandler;
import org.springframework.security.web.util.matcher.AntPathRequestMatcher;

/**
 * Central Spring Security 6 configuration for the Electronics Store web application.
 * <p>
 * Responsibilities:
 * <ul>
 *   <li>Defines the {@link SecurityFilterChain} that governs HTTP security rules.</li>
 *   <li>Configures CSRF protection – disabled only for REST API paths ({@code /api/**})
 *       and enabled (with the {@link CsrfTokenRequestAttributeHandler}) everywhere else.</li>
 *   <li>Sets up role-based URL access control.</li>
 *   <li>Configures form-based login and logout.</li>
 *   <li>Manages HTTP sessions: always-create policy with a maximum of one concurrent
 *       session per user (existing session is invalidated when a new login occurs).</li>
 *   <li>Registers the {@link BCryptPasswordEncoder}, {@link DaoAuthenticationProvider},
 *       and {@link AuthenticationManager} as Spring beans.</li>
 * </ul>
 * </p>
 *
 * <p>Method security (e.g. {@code @PreAuthorize}) is enabled via
 * {@link EnableMethodSecurity}.</p>
 */
@Configuration
@EnableWebSecurity
@EnableMethodSecurity(prePostEnabled = true)
@Slf4j
public class SecurityConfig {

    /**
     * Custom {@link org.springframework.security.core.userdetails.UserDetailsService}
     * that loads customer credentials from the database.
     */
    @Autowired
    private UserDetailsServiceImpl userDetailsService;

    // -------------------------------------------------------------------------
    // Security Filter Chain
    // -------------------------------------------------------------------------

    /**
     * Defines the primary {@link SecurityFilterChain} used by Spring Security.
     * <p>
     * <strong>CSRF:</strong> Disabled for {@code /api/**} (stateless REST calls);
     * a {@link CsrfTokenRequestAttributeHandler} is used for all other requests so
     * that the token is available as a request attribute in JSP views.
     * </p>
     * <p>
     * <strong>URL authorisation rules (first-match wins):</strong>
     * <ol>
     *   <li>Public GET pages and static resources – {@code permitAll}</li>
     *   <li>Authentication endpoints ({@code /login}, {@code /register}, etc.) –
     *       {@code permitAll}</li>
     *   <li>{@code /admin/**} – requires {@code ROLE_ADMIN}</li>
     *   <li>Customer-area pages and REST APIs – {@code authenticated}</li>
     *   <li>Any other request – {@code authenticated}</li>
     * </ol>
     * </p>
     * <p>
     * <strong>Session management:</strong> {@link SessionCreationPolicy#ALWAYS},
     * one session per user; an existing session is invalidated (not prevented) when
     * the same user logs in again from another client.
     * </p>
     *
     * @param http the {@link HttpSecurity} builder provided by Spring Security
     * @return the fully configured {@link SecurityFilterChain}
     * @throws Exception if any configuration step fails
     */
    @Bean
    public SecurityFilterChain securityFilterChain(HttpSecurity http) throws Exception {
        log.debug("Configuring Spring Security filter chain");

        // CSRF handler that exposes the token as a request attribute (for JSPs)
        CsrfTokenRequestAttributeHandler csrfHandler = new CsrfTokenRequestAttributeHandler();

        http
            // -----------------------------------------------------------------
            // CSRF – disabled for REST API; enabled for everything else
            // -----------------------------------------------------------------
            .csrf(csrf -> csrf
                .csrfTokenRequestHandler(csrfHandler)
                .ignoringRequestMatchers(new AntPathRequestMatcher("/api/**"))
            )

            // -----------------------------------------------------------------
            // URL-level authorisation
            // -----------------------------------------------------------------
            .authorizeHttpRequests(auth -> auth
                // Public storefront pages
                .requestMatchers(
                        new AntPathRequestMatcher("/"),
                        new AntPathRequestMatcher("/products/**"),
                        new AntPathRequestMatcher("/product/**"),
                        new AntPathRequestMatcher("/category/**"),
                        new AntPathRequestMatcher("/categories"),
                        new AntPathRequestMatcher("/search/**"),
                        new AntPathRequestMatcher("/cart")
                ).permitAll()

                // Public REST API endpoints
                .requestMatchers(
                        new AntPathRequestMatcher("/api/products/**"),
                        new AntPathRequestMatcher("/api/categories"),
                        new AntPathRequestMatcher("/api/auth/register"),
                        new AntPathRequestMatcher("/api/cart/**")
                ).permitAll()

                // Auth pages
                .requestMatchers(
                        new AntPathRequestMatcher("/login"),
                        new AntPathRequestMatcher("/login**"),
                        new AntPathRequestMatcher("/register"),
                        new AntPathRequestMatcher("/forgot-password")
                ).permitAll()

                // Static resources
                .requestMatchers(
                        new AntPathRequestMatcher("/resources/**"),
                        new AntPathRequestMatcher("/static/**"),
                        new AntPathRequestMatcher("/webjars/**"),
                        new AntPathRequestMatcher("/error/**")
                ).permitAll()

                // Admin area – ROLE_ADMIN only
                .requestMatchers(new AntPathRequestMatcher("/admin/**"))
                    .hasRole("ADMIN")

                // Authenticated customer area (pages + REST APIs)
                .requestMatchers(
                        new AntPathRequestMatcher("/checkout/**"),
                        new AntPathRequestMatcher("/orders"),
                        new AntPathRequestMatcher("/orders/**"),
                        new AntPathRequestMatcher("/order/**"),
                        new AntPathRequestMatcher("/profile/**"),
                        new AntPathRequestMatcher("/wishlist/**"),
                        new AntPathRequestMatcher("/api/wishlist/**"),
                        new AntPathRequestMatcher("/api/orders/**")
                ).authenticated()

                // All other requests require authentication
                .anyRequest().authenticated()
            )

            // -----------------------------------------------------------------
            // Form login
            // -----------------------------------------------------------------
            .formLogin(form -> form
                .loginPage("/login")
                .loginProcessingUrl("/login")
                .defaultSuccessUrl("/", true)
                .failureUrl("/login?error=true")
                .usernameParameter("email")
                .passwordParameter("password")
                .permitAll()
            )

            // -----------------------------------------------------------------
            // Logout
            // -----------------------------------------------------------------
            .logout(logout -> logout
                .logoutUrl("/logout")
                .logoutSuccessUrl("/login?logout=true")
                .invalidateHttpSession(true)
                .deleteCookies("JSESSIONID")
                .clearAuthentication(true)
                .permitAll()
            )

            // -----------------------------------------------------------------
            // Session management
            // -----------------------------------------------------------------
            .sessionManagement(session -> session
                .sessionCreationPolicy(SessionCreationPolicy.ALWAYS)
                .maximumSessions(1)
                    .maxSessionsPreventsLogin(false)
            )

            // -----------------------------------------------------------------
            // Exception handling
            // -----------------------------------------------------------------
            .exceptionHandling(ex -> ex
                .accessDeniedPage("/error/403")
            )

            // Wire in the custom DaoAuthenticationProvider
            .authenticationProvider(authenticationProvider());

        log.debug("Spring Security filter chain configured successfully");
        return http.build();
    }

    // -------------------------------------------------------------------------
    // Authentication beans
    // -------------------------------------------------------------------------

    /**
     * Provides the BCrypt password encoder used for hashing and verifying passwords.
     * The default cost factor (10) is used, providing a good balance between security
     * and performance.
     *
     * @return a {@link BCryptPasswordEncoder} with strength 10
     */
    @Bean
    public BCryptPasswordEncoder passwordEncoder() {
        return new BCryptPasswordEncoder();
    }

    /**
     * Exposes the Spring Security {@link AuthenticationManager} as a bean so that it
     * can be injected into controllers or services that need to perform programmatic
     * authentication (e.g. auto-login after registration).
     *
     * @param config the {@link AuthenticationConfiguration} auto-configured by Spring
     * @return the application-wide {@link AuthenticationManager}
     * @throws Exception if the manager cannot be retrieved
     */
    @Bean
    public AuthenticationManager authenticationManager(AuthenticationConfiguration config)
            throws Exception {
        return config.getAuthenticationManager();
    }

    /**
     * Configures the {@link DaoAuthenticationProvider} that integrates
     * {@link UserDetailsServiceImpl} with the {@link BCryptPasswordEncoder}.
     * <p>
     * Spring Security will use this provider to authenticate form-login requests by
     * loading the user via {@link UserDetailsServiceImpl#loadUserByUsername(String)}
     * and verifying the submitted password against the stored BCrypt hash.
     * </p>
     *
     * @return a fully wired {@link DaoAuthenticationProvider}
     */
    @Bean
    public DaoAuthenticationProvider authenticationProvider() {
        DaoAuthenticationProvider provider = new DaoAuthenticationProvider();
        provider.setUserDetailsService(userDetailsService);
        provider.setPasswordEncoder(passwordEncoder());
        return provider;
    }
}
