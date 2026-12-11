package com.hanzimaster.media;

import com.hanzimaster.common.ResourceNotFoundException;
import org.springframework.beans.factory.annotation.Value;
import org.springframework.core.io.FileSystemResource;
import org.springframework.core.io.Resource;
import org.springframework.http.MediaType;
import org.springframework.stereotype.Service;
import org.springframework.web.multipart.MultipartFile;

import java.io.IOException;
import java.nio.file.Files;
import java.nio.file.Path;
import java.security.MessageDigest;
import java.security.NoSuchAlgorithmException;
import java.util.HexFormat;
import java.util.Map;
import java.util.UUID;
import java.util.regex.Pattern;

@Service
public class MediaStorageService {

    private static final long MAX_IMAGE_BYTES = 5L * 1024 * 1024;
    private static final Pattern SAFE_FILENAME = Pattern.compile("^[a-zA-Z0-9._-]+$");
    private static final Map<String, String> ALLOWED_EXTENSIONS = Map.of(
            "image/jpeg", "jpg",
            "image/png", "png",
            "image/webp", "webp"
    );

    private final Path handwritingDir;

    public MediaStorageService(@Value("${app.media.upload-dir:./uploads}") String uploadDir) {
        this.handwritingDir = Path.of(uploadDir).toAbsolutePath().normalize().resolve("handwriting");
    }

    public record StoredMedia(
            String filename,
            String url,
            String sha256,
            String contentType
    ) {
    }

    public record LoadedMedia(
            Resource resource,
            MediaType mediaType
    ) {
    }

    public byte[] validateAndReadImage(MultipartFile file) {
        if (file == null || file.isEmpty()) {
            throw new IllegalArgumentException("Vui lòng chọn hoặc chụp một ảnh bài viết tay");
        }
        if (file.getSize() > MAX_IMAGE_BYTES) {
            throw new IllegalArgumentException("Ảnh vượt quá giới hạn 5MB. Vui lòng nén hoặc cắt gọn vùng viết.");
        }
        String contentType = normalizeContentType(file.getContentType());
        if (!ALLOWED_EXTENSIONS.containsKey(contentType)) {
            throw new IllegalArgumentException("Chỉ hỗ trợ ảnh JPG, PNG hoặc WebP");
        }
        try {
            return file.getBytes();
        } catch (IOException ex) {
            throw new IllegalArgumentException("Không thể đọc dữ liệu ảnh: " + ex.getMessage());
        }
    }

    public String normalizeContentType(String rawContentType) {
        if (rawContentType == null) return "";
        String lower = rawContentType.trim().toLowerCase();
        if ("image/jpg".equals(lower)) {
            return "image/jpeg";
        }
        return lower;
    }

    public String computeSha256(byte[] bytes) {
        try {
            byte[] digest = MessageDigest.getInstance("SHA-256").digest(bytes);
            return HexFormat.of().formatHex(digest);
        } catch (NoSuchAlgorithmException ex) {
            throw new IllegalStateException("SHA-256 unavailable", ex);
        }
    }

    public StoredMedia storeHandwritingImage(Long userId, byte[] bytes, String contentType) {
        String normalizedType = normalizeContentType(contentType);
        String ext = ALLOWED_EXTENSIONS.getOrDefault(normalizedType, "jpg");
        String filename = userId + "_" + UUID.randomUUID() + "." + ext;
        String sha256 = computeSha256(bytes);

        try {
            Files.createDirectories(handwritingDir);
            Path target = handwritingDir.resolve(filename).normalize();
            if (!target.startsWith(handwritingDir)) {
                throw new IllegalArgumentException("Đường dẫn file không hợp lệ");
            }
            Files.write(target, bytes);
            return new StoredMedia(filename, "/api/v1/media/handwriting/" + filename, sha256, normalizedType);
        } catch (IOException ex) {
            throw new IllegalStateException("Không thể lưu ảnh viết tay: " + ex.getMessage(), ex);
        }
    }

    public LoadedMedia loadHandwritingImage(String filename) {
        if (filename == null || !SAFE_FILENAME.matcher(filename).matches() || filename.contains("..")) {
            throw new ResourceNotFoundException("Không tìm thấy ảnh");
        }
        Path target = handwritingDir.resolve(filename).normalize();
        if (!target.startsWith(handwritingDir) || !Files.exists(target) || !Files.isRegularFile(target)) {
            throw new ResourceNotFoundException("Không tìm thấy ảnh: " + filename);
        }

        MediaType mediaType = MediaType.IMAGE_JPEG;
        String lower = filename.toLowerCase();
        if (lower.endsWith(".png")) {
            mediaType = MediaType.IMAGE_PNG;
        } else if (lower.endsWith(".webp")) {
            mediaType = MediaType.parseMediaType("image/webp");
        }
        return new LoadedMedia(new FileSystemResource(target), mediaType);
    }
}
