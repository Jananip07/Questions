-- ============================================================================
-- CTF – Secret Personality Quiz
-- MySQL 8.0 Database Schema
-- Full UTF-8 (utf8mb4) support for emojis and Tamil Unicode characters.
-- ============================================================================

CREATE DATABASE IF NOT EXISTS ctf_prank
    CHARACTER SET utf8mb4
    COLLATE utf8mb4_unicode_ci;

USE ctf_prank;

CREATE TABLE IF NOT EXISTS quiz_submissions (
    id INT UNSIGNED NOT NULL AUTO_INCREMENT,
    participant_name VARCHAR(120) NOT NULL,
    favourite_person VARCHAR(500) NOT NULL,
    favourite_food VARCHAR(500) NOT NULL,
    best_friend VARCHAR(500) NOT NULL,
    dream_destination VARCHAR(500) NOT NULL,
    secret_talent VARCHAR(500) NOT NULL,
    irritating_person VARCHAR(500) NOT NULL,
    biggest_dream VARCHAR(1000) NOT NULL,
    submitted_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
    PRIMARY KEY (id),
    KEY idx_participant_name (participant_name),
    KEY idx_submitted_at (submitted_at)
) ENGINE=InnoDB
  DEFAULT CHARSET=utf8mb4
  COLLATE=utf8mb4_unicode_ci;
