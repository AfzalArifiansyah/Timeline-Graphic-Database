-- Migration: multi-timeline (parent timelines + timeline_id on events).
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

-- Ensure default timeline exists for legacy events.
INSERT INTO `timelines` (`id`, `name`, `description`, `created_date`, `created_by`, `updated_date`, `updated_by`)
SELECT 'default-timeline', 'Timeline Utama', 'Timeline default untuk data peristiwa yang sudah ada.', NOW(6), 'system', NOW(6), 'system'
WHERE NOT EXISTS (SELECT 1 FROM `timelines` WHERE `id` = 'default-timeline');

ALTER TABLE `timeline_events`
  ADD COLUMN `timeline_id` VARCHAR(36) NULL AFTER `id`;

UPDATE `timeline_events`
SET `timeline_id` = 'default-timeline'
WHERE `timeline_id` IS NULL OR `timeline_id` = '';

ALTER TABLE `timeline_events`
  MODIFY COLUMN `timeline_id` VARCHAR(36) NOT NULL;

ALTER TABLE `timeline_events`
  ADD KEY `ix_timeline_events_timeline_id` (`timeline_id`);
