-- 5.5 custom mart: daily weather KPIs per airport
WITH daily AS (
    SELECT *
    FROM {{ref('prep_weather_daily')}}
),
add_kpis AS (
    SELECT *
        ,max_temp_c - min_temp_c AS temp_spread_c                       -- daily temperature spread
        ,COALESCE(precipitation_mm, 0) > 0 AS is_rainy_day
        ,COALESCE(max_snow_mm, 0) > 0 AS is_snowy_day
        ,COALESCE(sun_minutes, 0) >= 360 AS is_sunny_day                -- at least 6 hours of sunshine
        ,(COALESCE(precipitation_mm, 0) > 0 OR COALESCE(max_snow_mm, 0) > 0) AS is_wet_day
        ,(CASE
            WHEN avg_wind_speed_kmh < 1   THEN 'calm'
            WHEN avg_wind_speed_kmh < 6   THEN 'light air'
            WHEN avg_wind_speed_kmh < 12  THEN 'light breeze'
            WHEN avg_wind_speed_kmh < 20  THEN 'gentle breeze'
            WHEN avg_wind_speed_kmh < 29  THEN 'moderate breeze'
            WHEN avg_wind_speed_kmh < 39  THEN 'fresh breeze'
            WHEN avg_wind_speed_kmh < 50  THEN 'strong breeze'
            WHEN avg_wind_speed_kmh < 62  THEN 'near gale'
            WHEN avg_wind_speed_kmh < 75  THEN 'gale'
            WHEN avg_wind_speed_kmh < 89  THEN 'strong gale'
            WHEN avg_wind_speed_kmh < 103 THEN 'storm'
            WHEN avg_wind_speed_kmh < 118 THEN 'violent storm'
            WHEN avg_wind_speed_kmh >= 118 THEN 'hurricane'
        END) AS beaufort_scale                                          -- wind strength scale
    FROM daily
),
spell_groups AS (
    -- consecutive wet days get the same group number
    SELECT *
        ,ROW_NUMBER() OVER (PARTITION BY airport_code ORDER BY date)
         - ROW_NUMBER() OVER (PARTITION BY airport_code, is_wet_day ORDER BY date) AS spell_group
    FROM add_kpis
),
wet_spells AS (
    SELECT *
        ,CASE WHEN is_wet_day
              THEN ROW_NUMBER() OVER (PARTITION BY airport_code, is_wet_day, spell_group ORDER BY date)
              ELSE 0 END AS wet_spell_day                               -- 1st, 2nd, 3rd... wet day in a row
        ,CASE WHEN is_wet_day
              THEN COUNT(*) OVER (PARTITION BY airport_code, is_wet_day, spell_group)
              ELSE 0 END AS wet_spell_length                            -- total length of this wet spell
    FROM spell_groups
)
SELECT airport_code
    ,station_id
    ,date
    ,weekday
    ,month_name
    ,cw
    ,season
    ,avg_temp_c
    ,min_temp_c
    ,max_temp_c
    ,temp_spread_c
    ,precipitation_mm
    ,is_rainy_day
    ,max_snow_mm
    ,is_snowy_day
    ,avg_wind_speed_kmh
    ,wind_peakgust_kmh
    ,beaufort_scale
    ,sun_minutes
    ,is_sunny_day
    ,is_wet_day
    ,wet_spell_day
    ,wet_spell_length
FROM wet_spells
ORDER BY airport_code, date
