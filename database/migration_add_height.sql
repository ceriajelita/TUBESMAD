-- Migration: Add height field to health_records table
-- Run this migration to add height column for BMI calculation

ALTER TABLE health_records 
ADD COLUMN IF NOT EXISTS height DECIMAL(5,2); -- Tinggi badan (cm)

