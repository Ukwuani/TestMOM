-- Create table if it doesn't exist
CREATE TABLE IF NOT EXISTS industrial_data (
    id SERIAL PRIMARY KEY,
    station VARCHAR(50) NOT NULL,
    temperature NUMERIC(5,2),
    vibration_level NUMERIC(5,2),
    pressure NUMERIC(6,2),
    status VARCHAR(20),
    timestamp TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

-- Clear table if rerun
TRUNCATE TABLE industrial_data RESTART IDENTITY;

-- Insert dummy industrial data for 15 machine lines with time variations
-- Simulating 3 hourly readings per machine
DO $$
DECLARE
    i INT;
    j INT;
    temp NUMERIC(5,2);
    vib NUMERIC(5,2);
    press NUMERIC(6,2);
    stat TEXT;
    base_time TIMESTAMP := NOW() - INTERVAL '3 hours';
BEGIN
    FOR i IN 1..15 LOOP
        FOR j IN 0..2 LOOP
            temp := 65 + (RANDOM() * 10);         -- 65–75 °C
            vib := 0.18 + (RANDOM() * 0.12);      -- 0.18–0.30 g
            press := 98 + (RANDOM() * 7);         -- 98–105 psi
            stat := CASE 
                        WHEN RANDOM() < 0.7 THEN 'Running'
                        WHEN RANDOM() < 0.85 THEN 'Idle'
                        ELSE 'Maintenance'
                    END;
            INSERT INTO industrial_data (station, temperature, vibration_level, pressure, status, timestamp)
            VALUES (
                CONCAT('Line-', LPAD(i::TEXT, 2, '0')),
                temp,
                vib,
                press,
                stat,
                base_time + (j * INTERVAL '1 hour')
            );
        END LOOP;
    END LOOP;
END $$;
