package com.claimflow.service;

import org.springframework.beans.factory.annotation.Value;
import org.springframework.stereotype.Service;
import org.springframework.web.multipart.MultipartFile;

import java.io.IOException;
import java.nio.file.Files;
import java.nio.file.Path;
import java.nio.file.Paths;
import java.util.List;
import java.util.Set;
import java.util.UUID;

@Service
public class FileStorageService {

    private static final Set<String> ALLOWED_EXTENSIONS = Set.of("jpg", "jpeg", "png", "gif", "webp", "svg");

    @Value("${claimflow.upload-dir:C:/claimflowUpload}")
    private String uploadDir;

    public String saveImage(MultipartFile file) {
        if (file == null || file.isEmpty()) {
            return null;
        }
        String originalName = file.getOriginalFilename();
        if (originalName == null || !originalName.contains(".")) {
            throw new IllegalArgumentException("유효하지 않은 파일명입니다 / 無効なファイル名です");
        }
        String extension = originalName.substring(originalName.lastIndexOf(".") + 1).toLowerCase();
        if (!ALLOWED_EXTENSIONS.contains(extension)) {
            throw new IllegalArgumentException("이미지 파일(jpg, png, webp, gif, svg)만 업로드 가능합니다 / 画像ファイルのみアップロード可能です");
        }
        try {
            Path dirPath = Paths.get(uploadDir);
            Files.createDirectories(dirPath);
            String savedName = UUID.randomUUID() + "." + extension;
            file.transferTo(dirPath.resolve(savedName));
            return savedName;
        } catch (IOException e) {
            throw new RuntimeException("증빙 이미지 저장 중 오류가 발생했습니다", e);
        }
    }

    public void deletePhysicalFileIfNotSample(String savedName) {
        if (savedName == null || savedName.startsWith("sample-")) {
            return;
        }
        try {
            Path filePath = Paths.get(uploadDir).resolve(savedName);
            Files.deleteIfExists(filePath);
        } catch (IOException ignored) {
        }
    }
}
