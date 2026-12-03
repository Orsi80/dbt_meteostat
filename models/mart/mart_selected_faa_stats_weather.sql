-- for each airport daily, only the airports we collected weather data for
WITH departures AS (
    SELECT origin AS faa
        ,flight_date AS date
        ,COUNT(DISTINCT dest) AS nunique_to
        ,COUNT(*) AS dep_planned
        ,SUM(cancelled) AS dep_cancelled
        ,SUM(diverted) AS dep_diverted
        ,COUNT(*) - SUM(cancelled) - SUM(diverted) AS dep_n_flights
        ,COUNT(DISTINCT tail_number) AS dep_nunique_tails
        ,COUNT(DISTINCT airline) AS dep_nunique_airlines
    FROM {{ref('prep_flights')}}
    GROUP BY origin, flight_date
),
arrivals AS (
    SELECT dest AS faa
        ,flight_date AS date
        ,COUNT(DISTINCT origin) AS nunique_from
        ,COUNT(*) AS arr_planned
        ,SUM(cancelled) AS arr_cancelled
        ,SUM(diverted) AS arr_diverted
        ,COUNT(*) - SUM(cancelled) - SUM(diverted) AS arr_n_flights
        ,COUNT(DISTINCT tail_number) AS arr_nunique_tails
        ,COUNT(DISTINCT airline) AS arr_nunique_airlines
    FROM {{ref('prep_flights')}}
    GROUP BY dest, flight_date
),
total_stats AS (
    SELECT faa
        ,date
        ,COALESCE(d.nunique_to, 0) AS nunique_to
        ,COALESCE(a.nunique_from, 0) AS nunique_from
        ,COALESCE(d.dep_planned, 0) + COALESCE(a.arr_planned, 0) AS total_planned
        ,COALESCE(d.dep_cancelled, 0) + COALESCE(a.arr_cancelled, 0) AS total_cancelled
        ,COALESCE(d.dep_diverted, 0) + COALESCE(a.arr_diverted, 0) AS total_diverted
        ,COALESCE(d.dep_n_flights, 0) + COALESCE(a.arr_n_flights, 0) AS total_flights
        ,ROUND((COALESCE(d.dep_nunique_tails, 0) + COALESCE(a.arr_nunique_tails, 0)) / 2.0, 1) AS avg_nunique_tails
        ,ROUND((COALESCE(d.dep_nunique_airlines, 0) + COALESCE(a.arr_nunique_airlines, 0)) / 2.0, 1) AS avg_nunique_airlines
    FROM departures d
    FULL JOIN arrivals a USING (faa, date)
)
SELECT t.*
    ,ap.city
    ,ap.country
    ,ap.name
    ,w.min_temp_c
    ,w.max_temp_c
    ,w.precipitation_mm
    ,w.max_snow_mm
    ,w.avg_wind_direction
    ,w.avg_wind_speed_kmh
    ,w.wind_peakgust_kmh
FROM total_stats t
JOIN {{ref('prep_weather_daily')}} w            -- inner join keeps only the weather airports
    ON t.faa = w.airport_code AND t.date = w.date
LEFT JOIN {{ref('prep_airports')}} ap ON t.faa = ap.faa
ORDER BY t.faa, t.date
