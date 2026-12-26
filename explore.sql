SELECT 
    *
FROM 
    read_csv_auto('uav_flight_telemetry_2026.csv')
WHERE
    (flight_phase = 'TAKEOFF' AND
    altitude_agl_m > 0.5)
; 

-- Anomaly Hunting (Filtering + Sorting)
-- Goal: Find the top 10 moments where the drone flagged 
-- an anomaly (anomaly_flag = 1) and was flying 
-- highest off the ground.
SELECT timestamp_ms, flight_phase, altitude_agl_m,
         battery_voltage_v, motor_rpm, anomaly_flag
FROM read_csv_auto('uav_flight_telemetry_2026.csv')
WHERE 
    anomaly_flag = 1
ORDER BY altitude_agl_m DESC
LIMIT 10;

-- same as before, just rounding the timestamp to minutes for easier reading
SELECT 
  ROUND((timestamp_ms/1000)/60, 2) AS timestamp_mins,
  flight_phase,
  altitude_agl_m,
  battery_voltage_v, 
  motor_rpm, anomaly_flag
FROM read_csv_auto('uav_flight_telemetry_2026.csv')
WHERE 
    anomaly_flag = 1
ORDER BY altitude_agl_m DESC
LIMIT 10;



-- Mission Phase Summary (Grouping & Averages)
-- Goal: Group the telemetry data by each flight_phase
-- (takeoff, climb, loiter, etc.) and calculate:
-- 1. Total number of telemetry readings (COUNT)
-- 2. Average altitude (AVG(altitude_agl_m))
-- 3. Maximum ground speed (MAX(ground_speed_mps))
-- 4. Minimum battery voltage (MIN(battery_voltage_v))

SELECT 
    flight_phase,
    COUNT(*) AS total_readings,
    ROUND(AVG(altitude_agl_m), 2) AS avg_altitude_m,
    MAX(ground_speed_mps) AS top_speed_mps,
    MIN(battery_voltage_v) AS lowest_battery_v
FROM read_csv_auto(uav_flight_telemetry_2026.csv)
GROUP BY 
    flight_phase;
    
-- REAL-TIME POWER DRAW CALCULATION

SELECT 
    ROUND((timestamp_ms/1000)/60, 2) AS timestamp_mins,
    flight_phase,
    motor_rpm, 
    battery_voltage_v,
    battery_current_a,
    ROUND(battery_voltage_v * battery_current_a, 2) AS power_watts
FROM read_csv_auto('uav_flight_telemetry_2026.csv')
ORDER BY 
    power_watts DESC
LIMIT 5;

-- GPS Signal Health Check (Conditional Filtering)
-- to avoid getting 0 rows back, 
-- write thresholds before inspecting the real data distributions

SELECT
    MIN(gps_satellites) AS min_sats,
    MAX(gps_satellites) AS max_sats,
    MIN(gps_hdop) AS min_hdop,
    MAX(gps_hdop) AS max_hdop
FROM read_csv_auto('uav_flight_telemetry_2026.csv');

-- and then use the thresholds to caliberate the filters
-- by adjusting WHERE

SELECT
    flight_phase,
    COUNT(*) AS total_weak_readings,
    MIN(gps_satellites) AS lowest_satellites,
    MAX(gps_hdop) AS worst_hdop,
    ROUND(AVG(ground_speed_mps), 2) AS avg_speed
FROM 
    read_csv_auto('uav_flight_telemetry_2026.csv')
WHERE
    gps_satellites = 16 OR 
    gps_hdop >= 0.84
GROUP BY
    flight_phase;


-- WIND vs. AIRSPEED GAP

SELECT
    flight_phase,
    COUNT(*) AS readings,
    ROUND(AVG(ABS(airspeed_mps - ground_speed_mps)),2) AS avg_wind_gap
FROM
    read_csv_auto('uav_flight_telemetry_2026.csv')
GROUP BY
    flight_phase
ORDER BY
    avg_wind_gap DESC;