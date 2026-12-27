ALTER TABLE users
    ADD COLUMN chalkboard_owned BOOLEAN NOT NULL DEFAULT FALSE,
    ADD COLUMN chalkboard_active BOOLEAN NOT NULL DEFAULT FALSE,
    ADD CONSTRAINT chalkboard_requires_ownership CHECK (NOT chalkboard_active OR chalkboard_owned);
