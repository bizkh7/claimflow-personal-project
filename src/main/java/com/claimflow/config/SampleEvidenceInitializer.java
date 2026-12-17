package com.claimflow.config;

import org.springframework.beans.factory.annotation.Value;
import org.springframework.boot.ApplicationArguments;
import org.springframework.boot.ApplicationRunner;
import org.springframework.core.io.ClassPathResource;
import org.springframework.stereotype.Component;

import java.io.InputStream;
import java.nio.file.Files;
import java.nio.file.Path;
import java.nio.file.Paths;
import java.nio.file.StandardCopyOption;
import java.util.List;

@Component
public class SampleEvidenceInitializer implements ApplicationRunner {

    @Value("${claimflow.upload-dir:C:/claimflowUpload}")
    private String uploadDir;

    @Override
    public void run(ApplicationArguments args) {
        List<String> samples = List.of(
                "sample-leak-origin.svg",
                "sample-ceiling-damage.svg",
                "sample-estimate-doc.svg",
                "sample-property-damage.svg"
        );
        try {
            Path targetDir = Paths.get(uploadDir);
            Files.createDirectories(targetDir);
            for (String fileName : samples) {
                Path target = targetDir.resolve(fileName);
                if (!Files.exists(target)) {
                    ClassPathResource resource = new ClassPathResource("static/sample-evidence/" + fileName);
                    if (resource.exists()) {
                        try (InputStream in = resource.getInputStream()) {
                            Files.copy(in, target, StandardCopyOption.REPLACE_EXISTING);
                        }
                    }
                }
            }
        } catch (Exception ignored) {
        }
    }
}
