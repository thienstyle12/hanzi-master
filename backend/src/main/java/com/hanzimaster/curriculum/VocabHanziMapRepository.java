package com.hanzimaster.curriculum;

import org.springframework.data.jpa.repository.JpaRepository;

public interface VocabHanziMapRepository extends JpaRepository<VocabHanziMap, VocabHanziMap.VocabHanziMapId> {
    void deleteByVocabularyId(Long vocabularyId);
}
