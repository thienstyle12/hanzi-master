-- Hanzi Master Initial Schema (PostgreSQL 16)

CREATE TABLE users (
    id BIGSERIAL PRIMARY KEY,
    email VARCHAR(255) UNIQUE NOT NULL,
    password_hash VARCHAR(255) NOT NULL,
    display_name VARCHAR(120) NOT NULL,
    role VARCHAR(20) NOT NULL DEFAULT 'USER' CHECK (role IN ('USER', 'ADMIN')),
    streak_days INT NOT NULL DEFAULT 0,
    last_study_date DATE,
    daily_ai_quota_used INT NOT NULL DEFAULT 0,
    quota_reset_date DATE,
    created_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),
    updated_at TIMESTAMPTZ NOT NULL DEFAULT NOW()
);

CREATE TABLE courses (
    id BIGSERIAL PRIMARY KEY,
    code VARCHAR(50) UNIQUE NOT NULL,
    title VARCHAR(200) NOT NULL,
    description TEXT,
    order_index INT NOT NULL,
    created_at TIMESTAMPTZ NOT NULL DEFAULT NOW()
);

CREATE TABLE lessons (
    id BIGSERIAL PRIMARY KEY,
    course_id BIGINT NOT NULL REFERENCES courses(id) ON DELETE CASCADE,
    lesson_number INT NOT NULL,
    order_index INT NOT NULL,
    title VARCHAR(200) NOT NULL,
    lesson_type VARCHAR(20) NOT NULL CHECK (lesson_type IN ('PHONETICS', 'STANDARD')),
    summary TEXT,
    created_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),
    UNIQUE (course_id, lesson_number)
);

CREATE TABLE hanzi_characters (
    char_value VARCHAR(4) PRIMARY KEY,
    pinyin_default VARCHAR(30) NOT NULL,
    radical VARCHAR(10),
    stroke_count INT,
    decomposition VARCHAR(100),
    meaning_vi VARCHAR(255) NOT NULL,
    mnemonic_vi TEXT,
    confusable_chars JSONB NOT NULL DEFAULT '[]'::jsonb,
    first_lesson_id BIGINT REFERENCES lessons(id) ON DELETE SET NULL
);

CREATE TABLE vocabularies (
    id BIGSERIAL PRIMARY KEY,
    lesson_id BIGINT NOT NULL REFERENCES lessons(id) ON DELETE CASCADE,
    simplified VARCHAR(50) NOT NULL,
    pinyin VARCHAR(120) NOT NULL,
    part_of_speech VARCHAR(30),
    meaning_vi VARCHAR(255) NOT NULL,
    audio_url VARCHAR(500),
    example_sentence_zh TEXT,
    example_sentence_pinyin TEXT,
    example_sentence_vi TEXT,
    order_index INT NOT NULL DEFAULT 0
);

CREATE TABLE vocab_hanzi_map (
    vocab_id BIGINT NOT NULL REFERENCES vocabularies(id) ON DELETE CASCADE,
    hanzi_char VARCHAR(4) NOT NULL REFERENCES hanzi_characters(char_value) ON DELETE CASCADE,
    position INT NOT NULL,
    PRIMARY KEY (vocab_id, position)
);

CREATE TABLE grammar_points (
    id BIGSERIAL PRIMARY KEY,
    lesson_id BIGINT NOT NULL REFERENCES lessons(id) ON DELETE CASCADE,
    title VARCHAR(200) NOT NULL,
    pattern VARCHAR(255) NOT NULL,
    explanation_vi TEXT NOT NULL,
    examples_json JSONB NOT NULL DEFAULT '[]'::jsonb,
    order_index INT NOT NULL DEFAULT 0
);

CREATE TABLE exercises (
    id BIGSERIAL PRIMARY KEY,
    lesson_id BIGINT NOT NULL REFERENCES lessons(id) ON DELETE CASCADE,
    type VARCHAR(30) NOT NULL CHECK (type IN ('REORDER', 'CLOZE', 'CONFUSABLE_PICK', 'RADICAL_BUILD', 'DICTATION', 'TRANSLATION', 'ESSAY')),
    difficulty INT NOT NULL DEFAULT 1,
    prompt_json JSONB NOT NULL,
    accepted_answers_json JSONB NOT NULL DEFAULT '[]'::jsonb,
    required_vocab_ids JSONB NOT NULL DEFAULT '[]'::jsonb,
    max_lesson_order_index INT NOT NULL,
    order_index INT NOT NULL DEFAULT 0
);

CREATE TABLE user_lesson_progress (
    id BIGSERIAL PRIMARY KEY,
    user_id BIGINT NOT NULL REFERENCES users(id) ON DELETE CASCADE,
    lesson_id BIGINT NOT NULL REFERENCES lessons(id) ON DELETE CASCADE,
    status VARCHAR(20) NOT NULL DEFAULT 'LOCKED' CHECK (status IN ('LOCKED', 'IN_PROGRESS', 'COMPLETED')),
    mastery_percent INT NOT NULL DEFAULT 0,
    completed_at TIMESTAMPTZ,
    updated_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),
    UNIQUE (user_id, lesson_id)
);

CREATE TABLE user_srs_cards (
    id BIGSERIAL PRIMARY KEY,
    user_id BIGINT NOT NULL REFERENCES users(id) ON DELETE CASCADE,
    target_type VARCHAR(20) NOT NULL CHECK (target_type IN ('HANZI', 'VOCAB')),
    target_id VARCHAR(64) NOT NULL,
    direction VARCHAR(20) NOT NULL CHECK (direction IN ('RECOGNIZE', 'RECALL')),
    stability DOUBLE PRECISION NOT NULL DEFAULT 0,
    difficulty DOUBLE PRECISION NOT NULL DEFAULT 5.0,
    reps INT NOT NULL DEFAULT 0,
    lapses INT NOT NULL DEFAULT 0,
    state VARCHAR(20) NOT NULL DEFAULT 'NEW' CHECK (state IN ('NEW', 'LEARNING', 'REVIEW', 'RELEARNING')),
    last_review_at TIMESTAMPTZ,
    next_review_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),
    UNIQUE (user_id, target_type, target_id, direction)
);

CREATE TABLE submissions (
    id BIGSERIAL PRIMARY KEY,
    user_id BIGINT NOT NULL REFERENCES users(id) ON DELETE CASCADE,
    lesson_id BIGINT NOT NULL REFERENCES lessons(id) ON DELETE CASCADE,
    exercise_id BIGINT REFERENCES exercises(id) ON DELETE SET NULL,
    mode VARCHAR(30) NOT NULL CHECK (mode IN ('TYPED_ESSAY', 'HANDWRITING_WORD_LIST', 'HANDWRITING_ESSAY')),
    raw_text TEXT,
    image_url VARCHAR(500),
    image_sha256 VARCHAR(64),
    status VARCHAR(20) NOT NULL DEFAULT 'PENDING' CHECK (status IN ('PENDING', 'PROCESSING', 'COMPLETED', 'FAILED')),
    score INT,
    ai_feedback_json JSONB,
    user_self_correction_json JSONB,
    created_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),
    graded_at TIMESTAMPTZ
);

CREATE INDEX idx_lessons_course_order ON lessons(course_id, order_index);
CREATE INDEX idx_vocab_lesson ON vocabularies(lesson_id, order_index);
CREATE INDEX idx_hanzi_first_lesson ON hanzi_characters(first_lesson_id);
CREATE INDEX idx_srs_user_due ON user_srs_cards(user_id, next_review_at);
CREATE INDEX idx_submissions_user_hash ON submissions(user_id, image_sha256);
