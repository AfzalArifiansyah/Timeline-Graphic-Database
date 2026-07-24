-- Migration: add period_type + era columns; normalize years to absolute values.
-- Safe to re-run: column adds are guarded by existence checks in app seeder;
-- this script is for manual/ops use on existing databases.

USE `historical`;

-- Add columns if missing (MySQL 8+ does not support IF NOT EXISTS for ADD COLUMN in all versions;
-- run each statement only once, or use the app seeder EnsurePeriodColumnsAsync).

ALTER TABLE `timeline_events`
  ADD COLUMN `period_type` VARCHAR(20) NOT NULL DEFAULT 'single' AFTER `category`;

ALTER TABLE `timeline_events`
  ADD COLUMN `start_era` VARCHAR(2) NOT NULL DEFAULT 'M' AFTER `start_year`;

ALTER TABLE `timeline_events`
  ADD COLUMN `end_era` VARCHAR(2) NULL AFTER `end_year`;

ALTER TABLE `timeline_events`
  ADD KEY `ix_timeline_events_period_type` (`period_type`);

-- Backfill era from signed years, then convert years to absolute.
UPDATE `timeline_events`
SET
  `start_era` = CASE WHEN `start_year` < 0 THEN 'SM' ELSE 'M' END,
  `start_year` = ABS(`start_year`),
  `end_era` = CASE
    WHEN `end_year` IS NULL THEN NULL
    WHEN `end_year` < 0 THEN 'SM'
    ELSE 'M'
  END,
  `end_year` = CASE WHEN `end_year` IS NULL THEN NULL ELSE ABS(`end_year`) END,
  `period_type` = CASE
    WHEN `end_year` IS NOT NULL THEN 'range'
    ELSE 'single'
  END
WHERE `start_era` = 'M' OR `start_era` = 'SM' OR `period_type` IS NOT NULL;
