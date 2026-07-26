package com.electronicstore.web.config;

import com.electronicstore.web.interceptor.AdminMenuInterceptor;
import com.electronicstore.web.interceptor.CartInterceptor;
import com.fasterxml.jackson.databind.DeserializationFeature;
import com.fasterxml.jackson.databind.ObjectMapper;
import com.fasterxml.jackson.databind.SerializationFeature;
import com.fasterxml.jackson.datatype.jsr310.JavaTimeModule;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.context.annotation.Bean;
import org.springframework.context.annotation.Configuration;
import org.springframework.context.support.ReloadableResourceBundleMessageSource;
import org.springframework.http.converter.HttpMessageConverter;
import org.springframework.http.converter.json.MappingJackson2HttpMessageConverter;
import org.springframework.web.multipart.support.StandardServletMultipartResolver;
import org.springframework.web.servlet.config.annotation.EnableWebMvc;
import org.springframework.web.servlet.config.annotation.InterceptorRegistry;
import org.springframework.web.servlet.config.annotation.ResourceHandlerRegistry;
import org.springframework.web.servlet.config.annotation.WebMvcConfigurer;
import org.springframework.web.servlet.i18n.CookieLocaleResolver;
import org.springframework.web.servlet.i18n.LocaleChangeInterceptor;
import org.springframework.web.servlet.view.InternalResourceViewResolver;

import java.util.List;
import java.util.Locale;

/**
 * Primary Spring MVC configuration for the Electronics Store web application.
 * <p>
 * Implements {@link WebMvcConfigurer} to customise the MVC framework without
 * replacing the default Spring MVC infrastructure.  Key responsibilities:
 * <ul>
 *   <li>JSP view resolution via {@link InternalResourceViewResolver}.</li>
 *   <li>Static resource serving from the classpath and WebJars.</li>
 *   <li>Interceptor registration: {@link CartInterceptor} for all paths and
 *       {@link AdminMenuInterceptor} scoped to {@code /admin/**}.</li>
 *   <li>Internationalisation via {@link CookieLocaleResolver} and
 *       {@link LocaleChangeInterceptor}.</li>
 *   <li>File-upload support via {@link StandardServletMultipartResolver}.</li>
 *   <li>Jackson-based JSON message conversion with Java-time support.</li>
 * </ul>
 * </p>
 */
@Configuration
@EnableWebMvc
public class WebMvcConfig implements WebMvcConfigurer {

    /**
     * Interceptor that injects cart item count (and wishlist count) into every
     * request so that the header fragment can display live counts.
     */
    @Autowired
    private CartInterceptor cartInterceptor;

    /**
     * Interceptor that populates {@code activeAdminMenu} in the model for every
     * admin page, enabling the sidebar to highlight the current section.
     */
    @Autowired
    private AdminMenuInterceptor adminMenuInterceptor;

    // -------------------------------------------------------------------------
    // View Resolution
    // -------------------------------------------------------------------------

    /**
     * Configures the JSP view resolver.
     * <p>
     * Resolves logical view names returned by controllers to physical JSP files
     * located under {@code /WEB-INF/views/jsp/}.  An explicit {@code order} of
     * {@code 1} places this resolver before any content-negotiation resolvers.
     * </p>
     *
     * @return a configured {@link InternalResourceViewResolver}
     */
    @Bean
    public InternalResourceViewResolver viewResolver() {
        InternalResourceViewResolver resolver = new InternalResourceViewResolver();
        resolver.setPrefix("/WEB-INF/views/jsp/");
        resolver.setSuffix(".jsp");
        resolver.setOrder(1);
        return resolver;
    }

    // -------------------------------------------------------------------------
    // Static Resources
    // -------------------------------------------------------------------------

    /**
     * Maps URL patterns to classpath resource locations for static assets and
     * WebJar dependencies.
     * <ul>
     *   <li>{@code /resources/**} → {@code classpath:/static/}</li>
     *   <li>{@code /webjars/**}  → {@code classpath:/META-INF/resources/webjars/}</li>
     * </ul>
     *
     * @param registry the {@link ResourceHandlerRegistry} provided by the framework
     */
    @Override
    public void addResourceHandlers(ResourceHandlerRegistry registry) {
        registry.addResourceHandler("/resources/**")
                .addResourceLocations("classpath:/static/");

        registry.addResourceHandler("/webjars/**")
                .addResourceLocations("classpath:/META-INF/resources/webjars/");
    }

    // -------------------------------------------------------------------------
    // Interceptors
    // -------------------------------------------------------------------------

    /**
     * Registers request interceptors.
     * <ul>
     *   <li>{@link CartInterceptor} applies to all URL patterns ({@code /**}) so
     *       that cart and wishlist counts are always available in the view.</li>
     *   <li>{@link AdminMenuInterceptor} applies only to {@code /admin/**} to keep
     *       the admin sidebar active-state resolution scoped to admin views.</li>
     *   <li>{@link LocaleChangeInterceptor} applies to all URL patterns so that the
     *       {@code lang} query parameter can change the locale on any page.</li>
     * </ul>
     *
     * @param registry the {@link InterceptorRegistry} provided by the framework
     */
    @Override
    public void addInterceptors(InterceptorRegistry registry) {
        registry.addInterceptor(cartInterceptor)
                .addPathPatterns("/**");

        registry.addInterceptor(adminMenuInterceptor)
                .addPathPatterns("/admin/**");

        registry.addInterceptor(localeChangeInterceptor());
    }

    // -------------------------------------------------------------------------
    // Internationalisation
    // -------------------------------------------------------------------------

    /**
     * Configures the message source for internationalised strings.
     * <p>
     * Loads property files matching {@code classpath:messages*.properties},
     * uses UTF-8 encoding, and caches entries for one hour (3600 seconds).
     * </p>
     *
     * @return a configured {@link ReloadableResourceBundleMessageSource}
     */
    @Bean
    public ReloadableResourceBundleMessageSource messageSource() {
        ReloadableResourceBundleMessageSource messageSource =
                new ReloadableResourceBundleMessageSource();
        messageSource.setBasename("classpath:messages");
        messageSource.setDefaultEncoding("UTF-8");
        messageSource.setCacheSeconds(3600);
        return messageSource;
    }

    /**
     * Provides a {@link LocaleChangeInterceptor} that reads the {@code lang} query
     * parameter from any incoming request and updates the current locale accordingly.
     * <p>
     * Example: {@code GET /products?lang=fr} switches the locale to French.
     * </p>
     *
     * @return a {@link LocaleChangeInterceptor} keyed on the {@code lang} parameter
     */
    @Bean
    public LocaleChangeInterceptor localeChangeInterceptor() {
        LocaleChangeInterceptor interceptor = new LocaleChangeInterceptor();
        interceptor.setParamName("lang");
        return interceptor;
    }

    /**
     * Provides a cookie-based {@link CookieLocaleResolver} that persists the
     * user's locale preference across sessions.
     * <p>
     * Falls back to {@link Locale#ENGLISH} when no cookie is present.
     * </p>
     *
     * @return a {@link CookieLocaleResolver} with a default locale of
     *         {@link Locale#ENGLISH}
     */
    @Bean
    public CookieLocaleResolver localeResolver() {
        CookieLocaleResolver resolver = new CookieLocaleResolver();
        resolver.setDefaultLocale(Locale.ENGLISH);
        return resolver;
    }

    // -------------------------------------------------------------------------
    // Multipart
    // -------------------------------------------------------------------------

    /**
     * Registers the standard Servlet 3.0+ multipart resolver for file-upload
     * support.
     * <p>
     * The actual size limits are configured via the {@code multipart-config}
     * element in {@code web.xml} (or programmatically in the web initialiser).
     * </p>
     *
     * @return a {@link StandardServletMultipartResolver}
     */
    @Bean
    public StandardServletMultipartResolver multipartResolver() {
        return new StandardServletMultipartResolver();
    }

    // -------------------------------------------------------------------------
    // Message Converters (JSON)
    // -------------------------------------------------------------------------

    /**
     * Replaces the default set of {@link HttpMessageConverter} instances with a
     * single Jackson-based converter.
     * <p>
     * Using {@code configureMessageConverters} (rather than
     * {@code extendMessageConverters}) disables the auto-configured converters
     * and gives full control over serialisation.  The Jackson converter is built
     * from the {@link #objectMapper()} bean so that all serialisation settings are
     * consistent across the application.
     * </p>
     *
     * @param converters the mutable list of converters maintained by the framework
     */
    @Override
    public void configureMessageConverters(List<HttpMessageConverter<?>> converters) {
        converters.add(new MappingJackson2HttpMessageConverter(objectMapper()));
    }

    /**
     * Creates and configures the application-wide Jackson {@link ObjectMapper}.
     * <p>
     * Settings applied:
     * <ul>
     *   <li>Registers {@link JavaTimeModule} so that Java 8 date/time types
     *       (e.g. {@code LocalDate}, {@code LocalDateTime}, {@code Instant})
     *       are serialised correctly.</li>
     *   <li>Disables {@link SerializationFeature#WRITE_DATES_AS_TIMESTAMPS} so
     *       dates are rendered as ISO-8601 strings rather than Unix timestamps.</li>
     *   <li>Disables {@link DeserializationFeature#FAIL_ON_UNKNOWN_PROPERTIES} to
     *       allow forward compatibility when extra JSON fields are received.</li>
     * </ul>
     * </p>
     *
     * @return a fully configured {@link ObjectMapper}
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
