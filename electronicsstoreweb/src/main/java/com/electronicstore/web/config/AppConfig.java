package com.electronicstore.web.config;

import com.fasterxml.jackson.databind.DeserializationFeature;
import com.fasterxml.jackson.databind.ObjectMapper;
import com.fasterxml.jackson.databind.SerializationFeature;
import com.fasterxml.jackson.datatype.jsr310.JavaTimeModule;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.context.annotation.Bean;
import org.springframework.context.annotation.ComponentScan;
import org.springframework.context.annotation.Configuration;
import org.springframework.context.annotation.ImportResource;
import org.springframework.context.annotation.PropertySource;
import org.springframework.core.env.Environment;

/**
 * Root application configuration class for the Electronics Store.
 * <p>
 * This class is the top-level Spring {@link Configuration} that is bootstrapped by
 * the web application initialiser.  It is responsible for:
 * <ul>
 *   <li>Loading externalized properties from {@code classpath:application.properties}
 *       via {@link PropertySource}.</li>
 *   <li>Enabling component scanning across <em>all</em> sub-packages of
 *       {@code com.electronicstore}, which includes the core, service, facade and
 *       web layers.</li>
 *   <li>Importing the XML-based Spring context files that define the persistence
 *       layer ({@code applicationContext-core.xml}) and the facade layer
 *       ({@code applicationContext-facades.xml}).</li>
 *   <li>Publishing the application-wide Jackson {@link ObjectMapper} bean.</li>
 * </ul>
 * </p>
 *
 * <p><strong>Note:</strong> Web-layer MVC configuration is handled separately in
 * {@link WebMvcConfig}, and security configuration is handled in
 * {@code com.electronicstore.web.security.SecurityConfig}.</p>
 */
@Configuration
@PropertySource("classpath:application.properties")
@ComponentScan(basePackages = {"com.electronicstore"})
@ImportResource({
        "classpath:applicationContext-core.xml",
        "classpath:applicationContext-facades.xml"
})
public class AppConfig {

    /**
     * Provides access to externalized application properties loaded from
     * {@code application.properties} (and any active Spring profile overrides).
     * <p>
     * Inject {@link Environment} into any bean that needs to read a property value
     * without using {@code @Value}; for example:
     * <pre>{@code
     * String host = environment.getProperty("mail.host");
     * }</pre>
     * </p>
     */
    @Autowired
    private Environment environment;

    /**
     * Configures the application-wide Jackson {@link ObjectMapper}.
     * <p>
     * This bean is used by the REST layer ({@link WebMvcConfig#configureMessageConverters})
     * and by any service that needs programmatic JSON serialisation/deserialisation.
     * Settings applied:
     * <ul>
     *   <li>{@link JavaTimeModule} – enables native handling of {@code java.time.*}
     *       types ({@code LocalDate}, {@code LocalDateTime}, {@code Instant}, etc.).</li>
     *   <li>{@link SerializationFeature#WRITE_DATES_AS_TIMESTAMPS} disabled –
     *       date/time values are written as ISO-8601 strings.</li>
     *   <li>{@link DeserializationFeature#FAIL_ON_UNKNOWN_PROPERTIES} disabled –
     *       extra fields present in incoming JSON are silently ignored, enabling
     *       forward-compatible API consumers.</li>
     * </ul>
     * </p>
     *
     * @return a fully configured, reusable {@link ObjectMapper} instance
     */
    @Bean
    public ObjectMapper objectMapper() {
        ObjectMapper mapper = new ObjectMapper();
        mapper.registerModule(new JavaTimeModule());
        mapper.disable(SerializationFeature.WRITE_DATES_AS_TIMESTAMPS);
        mapper.disable(DeserializationFeature.FAIL_ON_UNKNOWN_PROPERTIES);
        return mapper;
    }
}
