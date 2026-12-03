-- all weather stats from prep_weather_daily aggregated weekly per airport
SELECT airport_code
    ,station_id
    ,DATE_TRUNC('week', date)::DATE AS week_start           -- monday of the week
    ,DATE_PART('isoyear', DATE_TRUNC('week', date)) AS date_year
    ,DATE_PART('week', DATE_TRUNC('week', date)) AS cw
    ,COUNT(*) AS n_days
    ,ROUND(AVG(avg_temp_c), 1) AS avg_temp_c
    ,MIN(min_temp_c) AS min_temp_c
    ,MAX(max_temp_c) AS max_temp_c
    ,SUM(precipitation_mm) AS total_precipitation_mm
    ,MAX(max_snow_mm) AS max_snow_mm
    ,MODE() WITHIN GROUP (ORDER BY avg_wind_direction) AS mode_wind_direction
    ,ROUND(AVG(avg_wind_speed_kmh), 1) AS avg_wind_speed_kmh
    ,MAX(wind_peakgust_kmh) AS max_wind_peakgust_kmh
    ,ROUND(AVG(avg_pressure_hpa), 1) AS avg_pressure_hpa
    ,SUM(sun_minutes) AS total_sun_minutes
FROM {{ref('prep_weather_daily')}}
GROUP BY airport_code, station_id, DATE_TRUNC('week', date)
ORDER BY airport_code, week_start
