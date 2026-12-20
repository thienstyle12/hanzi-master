package com.hanzimaster.exercise;

import com.fasterxml.jackson.databind.ObjectMapper;
import com.hanzimaster.exercise.dto.ExerciseDtos.SentenceUsageExplanationDto;
import org.junit.jupiter.api.Test;

import java.util.List;

import static org.junit.jupiter.api.Assertions.assertFalse;
import static org.junit.jupiter.api.Assertions.assertTrue;

class DialogueAndUsageAssistantTest {

    @Test
    void busyQuestionUsesCorrectLexicalTonesAndDoesNotClaimThirdToneSandhi() {
        DialogueAndUsageAssistant assistant = new DialogueAndUsageAssistant(new ObjectMapper());

        SentenceUsageExplanationDto explanation = assistant.explainSentenceUsage(
                null,
                ExerciseType.REORDER,
                "你忙吗？",
                "你忙吗",
                "Nǐ máng ma?",
                "Bạn bận không?",
                List.of(),
                List.of()
        );

        assertTrue(explanation.notesVi().contains("忙 đọc là máng (thanh 2)"));
        assertTrue(explanation.notesVi().contains("Pinyin chuẩn là Nǐ máng ma"));
        assertFalse(explanation.notesVi().contains("đều là thanh 3"));
    }
}
