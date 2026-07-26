package com.electronicstore.core.service.impl;

import com.electronicstore.core.model.CustomerModel;
import com.electronicstore.core.service.EmailService;
import jakarta.mail.MessagingException;
import jakarta.mail.internet.MimeMessage;
import lombok.RequiredArgsConstructor;
import lombok.extern.slf4j.Slf4j;
import org.springframework.beans.factory.annotation.Value;
import org.springframework.mail.javamail.JavaMailSender;
import org.springframework.mail.javamail.MimeMessageHelper;
import org.springframework.stereotype.Service;

@Service("emailService")
@RequiredArgsConstructor
@Slf4j
public class EmailServiceImpl implements EmailService {

    private final JavaMailSender mailSender;

    @Value("${mail.from:noreply@electronicshub.com}")
    private String mailFrom;

    @Value("${mail.username:admin@electronicshub.com}")
    private String adminEmail;

    @Override
    public void sendAdminRegistrationNotification(CustomerModel newCustomer) {
        try {
            log.info("Sending admin notification for new customer: {}", newCustomer.getEmail());
            
            MimeMessage message = mailSender.createMimeMessage();
            MimeMessageHelper helper = new MimeMessageHelper(message, true, "UTF-8");
            
            helper.setFrom(mailFrom);
            helper.setTo(adminEmail); // Send to the admin's email
            helper.setSubject("New Customer Registration: " + newCustomer.getFirstName() + " " + newCustomer.getLastName());
            
            String content = "<h3>New Customer Registration</h3>"
                    + "<p>A new customer has created an account on the store.</p>"
                    + "<ul>"
                    + "<li><strong>Name:</strong> " + newCustomer.getFirstName() + " " + newCustomer.getLastName() + "</li>"
                    + "<li><strong>Email:</strong> " + newCustomer.getEmail() + "</li>"
                    + "<li><strong>Role:</strong> " + newCustomer.getRole() + "</li>"
                    + "</ul>"
                    + "<p><em>This is an automated notification from ElectronicsHub.</em></p>";
                    
            helper.setText(content, true); // true = HTML
            
            mailSender.send(message);
            log.info("Admin notification sent successfully to {}", adminEmail);
            
        } catch (MessagingException e) {
            log.error("Failed to send admin notification for customer: {}", newCustomer.getEmail(), e);
        } catch (Exception e) {
            // Catch authentication exceptions (e.g. invalid app password)
            log.error("Email service error while sending admin notification. Check SMTP configuration and App Password.", e);
        }
    }
}
