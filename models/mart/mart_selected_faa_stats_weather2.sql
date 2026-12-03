WITH departures AS (
    SELECT origin AS faa, flight_date AS date
        ,COUNT(DISTINCT dest) AS nunique_to
        ,COUNT() AS dep_planned
        ,SUM(cancelled) AS dep_cancelled
        ,SUM(diverted) AS dep_diverted
        ,COUNT() - SUM(cancelled) - SUM(diverted) AS dep_occurred
    FROM {{ ref('prep_flights') }}
    GROUP BY origin, flight_date
),
arrivals AS (
    SELECT dest AS faa, flight_date AS date
        ,COUNT(DISTINCT origin) AS nunique_from
        ,COUNT() AS arr_planned
        ,SUM(cancelled) AS arr_cancelled
        ,SUM(diverted) AS arr_diverted
        ,COUNT() - SUM(cancelled) - SUM(diverted) AS arr_occurred
    FROM {{ ref('prep_flights') }}
    GROUP BY dest, flight_date
),
daily_stats AS (
    SELECT faa, date
        ,d.nunique_to, a.nunique_from
        ,d.dep_planned + a.arr_planned AS total_planned
        ,d.dep_cancelled + a.arr_cancelled AS total_cancelled
        ,d.dep_diverted + a.arr_diverted AS total_diverted
        ,d.dep_occurred + a.arr_occurred AS total_occurred
    FROM departures d
    JOIN arrivals a USING (faa, date)
)
SELECT s.*
    ,ap.name, ap.city, ap.country
    ,w.min_temp_c, w.max_temp_c
    ,w.precipitation_mm, w.max_snow_mm
    ,w.avg_wind_direction, w.avg_wind_speed_kmh, w.wind_peakgust_kmh
FROM daily_stats s
JOIN {{ ref('prep_weather_daily') }} w
    ON s.faa = w.airport_code AND s.date = w.date
LEFT JOIN {{ ref('prep_airports') }} ap USING (faa)
