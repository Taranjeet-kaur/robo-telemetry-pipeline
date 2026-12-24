SELECT 
    *
FROM 
    read_csv_auto('uav_flight_telemetry_2026.csv')
WHERE
    (flight_phase = 'TAKEOFF' AND
    altitude_agl_m > 0.5)
; 