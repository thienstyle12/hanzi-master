package com.hanzimaster.translation;

import com.hanzimaster.common.ApiResponse;
import com.hanzimaster.translation.dto.TranslationDtos.TextTranslateRequest;
import com.hanzimaster.translation.dto.TranslationDtos.TranslationDirection;
import com.hanzimaster.translation.dto.TranslationDtos.TranslationResultDto;
import com.hanzimaster.translation.dto.TranslationDtos.TranslationStatusDto;
import jakarta.validation.Valid;
import lombok.RequiredArgsConstructor;
import org.springframework.http.MediaType;
import org.springframework.web.bind.annotation.*;
import org.springframework.web.multipart.MultipartFile;

import java.io.IOException;

@RestController
@RequestMapping("/api/v1/translate")
@RequiredArgsConstructor
public class TranslationController {

    private final TranslationService translationService;

    @GetMapping("/status")
    public ApiResponse<TranslationStatusDto> status() {
        return ApiResponse.ok(translationService.getStatus());
    }

    @PostMapping("/text")
    public ApiResponse<TranslationResultDto> translateText(@Valid @RequestBody TextTranslateRequest request) {
        return ApiResponse.ok(translationService.translateText(request));
    }

    @PostMapping(value = "/image", consumes = MediaType.MULTIPART_FORM_DATA_VALUE)
    public ApiResponse<TranslationResultDto> translateImage(
            @RequestParam("file") MultipartFile file,
            @RequestParam(value = "direction", defaultValue = "AUTO") TranslationDirection direction
    ) throws IOException {
        return ApiResponse.ok(translationService.translateImage(file, direction));
    }

    @PostMapping(value = "/voice", consumes = MediaType.MULTIPART_FORM_DATA_VALUE)
    public ApiResponse<TranslationResultDto> translateVoice(
            @RequestParam("file") MultipartFile file,
            @RequestParam(value = "direction", defaultValue = "AUTO") TranslationDirection direction
    ) throws IOException {
        return ApiResponse.ok(translationService.translateVoice(file, direction));
    }
}
