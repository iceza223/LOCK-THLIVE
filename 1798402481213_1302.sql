-- THLIVE-LOCK MySQL schema for PHP API migration
-- Select the intended MySQL database in phpMyAdmin before importing this file.
-- IDs are CHAR(36); the PHP API should assign UUID strings on insert.
-- MySQL 5.7+/MariaDB 10.2+ recommended; InnoDB and utf8mb4 required.

CREATE TABLE IF NOT EXISTS `lock_keys` (
  `id` CHAR(36) NOT NULL,
  `code` VARCHAR(191) NOT NULL,
  `label` VARCHAR(191) NULL,
  `is_active` TINYINT(1) NOT NULL DEFAULT 1,
  `expires_at` DATETIME(3) NULL,
  `max_devices` INT NOT NULL DEFAULT 1,
  `created_at` DATETIME(3) NOT NULL DEFAULT CURRENT_TIMESTAMP(3),
  PRIMARY KEY (`id`),
  UNIQUE KEY `lock_keys_code_uq` (`code`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

CREATE TABLE IF NOT EXISTS `lock_key_devices` (
  `id` CHAR(36) NOT NULL,
  `key_id` CHAR(36) NOT NULL,
  `device_hash` CHAR(64) NOT NULL,
  `ip` VARCHAR(64) NULL,
  `user_agent` VARCHAR(500) NULL,
  `device_model` VARCHAR(191) NULL,
  `device_platform` VARCHAR(100) NULL,
  `device_platform_version` VARCHAR(100) NULL,
  `model_source` VARCHAR(100) NULL,
  `app_name` VARCHAR(80) NULL,
  `username` VARCHAR(80) NULL,
  `first_seen_at` DATETIME(3) NOT NULL DEFAULT CURRENT_TIMESTAMP(3),
  `last_seen_at` DATETIME(3) NOT NULL DEFAULT CURRENT_TIMESTAMP(3),
  PRIMARY KEY (`id`),
  UNIQUE KEY `lock_key_devices_key_hash_uq` (`key_id`, `device_hash`),
  KEY `lock_key_devices_key_id_idx` (`key_id`),
  KEY `lock_key_devices_last_seen_idx` (`last_seen_at`),
  CONSTRAINT `lock_key_devices_key_fk`
    FOREIGN KEY (`key_id`) REFERENCES `lock_keys` (`id`) ON DELETE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

CREATE TABLE IF NOT EXISTS `lock_verify_logs` (
  `id` CHAR(36) NOT NULL,
  `code` VARCHAR(191) NULL,
  `key_id` CHAR(36) NULL,
  `label` VARCHAR(191) NULL,
  `ip` VARCHAR(64) NULL,
  `user_agent` VARCHAR(500) NULL,
  `valid` TINYINT(1) NOT NULL DEFAULT 0,
  `reason` VARCHAR(80) NULL,
  `device_model` VARCHAR(191) NULL,
  `device_platform` VARCHAR(100) NULL,
  `app_name` VARCHAR(80) NULL,
  `username` VARCHAR(80) NULL,
  `created_at` DATETIME(3) NOT NULL DEFAULT CURRENT_TIMESTAMP(3),
  PRIMARY KEY (`id`),
  KEY `lock_verify_logs_created_idx` (`created_at`),
  KEY `lock_verify_logs_ip_created_idx` (`ip`, `created_at`),
  KEY `lock_verify_logs_key_id_idx` (`key_id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

CREATE TABLE IF NOT EXISTS `app_settings` (
  `key` VARCHAR(191) NOT NULL,
  `value` JSON NOT NULL,
  `updated_at` DATETIME(3) NOT NULL DEFAULT CURRENT_TIMESTAMP(3)
    ON UPDATE CURRENT_TIMESTAMP(3),
  PRIMARY KEY (`key`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
