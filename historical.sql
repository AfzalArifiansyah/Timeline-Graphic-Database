-- Timeline Historical Database Schema
-- Database: historical
-- Engine: MySQL / MariaDB

CREATE DATABASE IF NOT EXISTS `historical`
  CHARACTER SET utf8mb4
  COLLATE utf8mb4_unicode_ci;

USE `historical`;

CREATE TABLE IF NOT EXISTS `timelines` (
  `id` VARCHAR(36) NOT NULL,
  `name` VARCHAR(255) NOT NULL,
  `description` LONGTEXT NULL,
  `created_date` DATETIME(6) NOT NULL,
  `created_by` VARCHAR(100) NULL,
  `updated_date` DATETIME(6) NOT NULL,
  `updated_by` VARCHAR(100) NULL,
  `deleted_date` DATETIME(6) NULL,
  `deleted_by` VARCHAR(100) NULL,
  PRIMARY KEY (`id`),
  KEY `ix_timelines_name` (`name`),
  KEY `ix_timelines_deleted_date` (`deleted_date`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

CREATE TABLE IF NOT EXISTS `timeline_events` (
  `id` VARCHAR(36) NOT NULL,
  `timeline_id` VARCHAR(36) NOT NULL,
  `name` VARCHAR(255) NOT NULL,
  `description` LONGTEXT NOT NULL,
  `category` VARCHAR(50) NOT NULL,
  -- period_type: 'single' (Tahun Tunggal) | 'range' (Range Tahun)
  `period_type` VARCHAR(20) NOT NULL DEFAULT 'single',
  -- Absolute year number (always positive). Era is in start_era / end_era.
  `start_year` INT NOT NULL,
  `start_era` VARCHAR(2) NOT NULL DEFAULT 'M',
  `start_month` INT NULL,
  `start_day` INT NULL,
  `end_year` INT NULL,
  `end_era` VARCHAR(2) NULL,
  `end_month` INT NULL,
  `end_day` INT NULL,
  `is_estimated` TINYINT(1) NOT NULL DEFAULT 1,
  `period_label` VARCHAR(255) NULL,
  `thumbnail_url` LONGTEXT NULL,
  `related_group_id` VARCHAR(100) NULL,
  `history_path_label` VARCHAR(255) NULL,
  `source` VARCHAR(500) NULL,
  `notes` LONGTEXT NULL,
  `sort_order` INT NOT NULL DEFAULT 0,
  `is_deleted` TINYINT(1) NOT NULL DEFAULT 0,
  `created_at` DATETIME(6) NOT NULL,
  `updated_at` DATETIME(6) NOT NULL,
  `created_by` VARCHAR(100) NULL,
  `updated_by` VARCHAR(100) NULL,
  PRIMARY KEY (`id`),
  KEY `ix_timeline_events_timeline_id` (`timeline_id`),
  KEY `ix_timeline_events_name` (`name`),
  KEY `ix_timeline_events_category` (`category`),
  KEY `ix_timeline_events_start_year` (`start_year`),
  KEY `ix_timeline_events_period_type` (`period_type`),
  KEY `ix_timeline_events_related_group` (`related_group_id`),
  KEY `ix_timeline_events_is_deleted` (`is_deleted`),
  CONSTRAINT `fk_timeline_events_timeline`
    FOREIGN KEY (`timeline_id`) REFERENCES `timelines` (`id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

CREATE TABLE IF NOT EXISTS `timeline_settings` (
  `setting_key` VARCHAR(100) NOT NULL,
  `setting_value` VARCHAR(1000) NOT NULL,
  `description` VARCHAR(500) NULL,
  `updated_at` DATETIME(6) NOT NULL,
  PRIMARY KEY (`setting_key`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
