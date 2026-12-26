CSV_FILE = "uav_flight_telemetry_2026.csv"

# 1. Takeoff altitude filter
TAKEOFF_CLIMB_QUERY = f"""
SELECT *
FROM read_csv_auto('{CSV_FILE}')
WHERE flight_phase = 'TAKEOFF' AND altitude_agl_m > 0.5;
"""

# 2. Top 10 highest-altitude anomaly events (time converted to minutes)
TOP_ANOMALIES_QUERY = f"""
SELECT 
    ROUND((timestamp_ms / 1000) / 60, 2) AS timestamp_mins,
    flight_phase,
    altitude_agl_m,
    battery_voltage_v, 
    motor_rpm,
    anomaly_flag
FROM read_csv_auto('{CSV_FILE}')
WHERE anomaly_flag = 1
ORDER BY altitude_agl_m DESC
LIMIT 10;
"""

# 3. Mission phase summary (counts, avg altitude, max speed, min voltage)
PHASE_SUMMARY_QUERY = f"""
SELECT 
    flight_phase,
    COUNT(*) AS total_readings,
    ROUND(AVG(altitude_agl_m), 2) AS avg_altitude_m,
    MAX(ground_speed_mps) AS top_speed_mps,
    MIN(battery_voltage_v) AS lowest_battery_v
FROM read_csv_auto('{CSV_FILE}')
GROUP BY flight_phase;
"""

# 4. Top 5 peak electrical power draw moments (Watts = Volts * Amps)
PEAK_POWER_QUERY = f"""
SELECT 
    ROUND((timestamp_ms / 1000) / 60, 2) AS timestamp_mins,
    flight_phase,
    motor_rpm, 
    battery_voltage_v,
    battery_current_a,
    ROUND(battery_voltage_v * battery_current_a, 2) AS power_watts
FROM read_csv_auto('{CSV_FILE}')
ORDER BY power_watts DESC
LIMIT 5;
"""

# 5. GPS signal health bounds (min/max satellite count and HDOP)
GPS_BOUNDS_QUERY = f"""
SELECT
    MIN(gps_satellites) AS min_sats,
    MAX(gps_satellites) AS max_sats,
    MIN(gps_hdop) AS min_hdop,
    MAX(gps_hdop) AS max_hdop
FROM read_csv_auto('{CSV_FILE}');
"""

# 6. Weakest GPS signal occurrences grouped by flight phase
WEAK_GPS_BY_PHASE_QUERY = f"""
SELECT
    flight_phase,
    COUNT(*) AS total_weak_readings,
    MIN(gps_satellites) AS lowest_satellites,
    MAX(gps_hdop) AS worst_hdop,
    ROUND(AVG(ground_speed_mps), 2) AS avg_speed
FROM read_csv_auto('{CSV_FILE}')
WHERE gps_satellites = 16 OR gps_hdop >= 0.84
GROUP BY flight_phase;
"""

# 7. Average wind vs. airspeed delta per flight phase
WIND_GAP_BY_PHASE_QUERY = f"""
SELECT
    flight_phase,
    COUNT(*) AS readings,
    ROUND(AVG(ABS(airspeed_mps - ground_speed_mps)), 2) AS avg_wind_gap
FROM read_csv_auto('{CSV_FILE}')
GROUP BY flight_phase
ORDER BY avg_wind_gap DESC;
"""
