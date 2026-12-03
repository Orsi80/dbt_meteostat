-- for each route over all time
WITH route_stats AS (
    SELECT origin
        ,dest
        ,COUNT(*) AS total_flights
        ,COUNT(DISTINCT tail_number) AS nunique_tails
        ,COUNT(DISTINCT airline) AS nunique_airlines
        ,AVG(actual_elapsed_time_interval) AS avg_actual_elapsed_time
        ,AVG(arr_delay_interval) AS avg_arr_delay
        ,MAX(arr_delay_interval) AS max_arr_delay
        ,MIN(arr_delay_interval) AS min_arr_delay
        ,SUM(cancelled) AS total_cancelled
        ,SUM(diverted) AS total_diverted
    FROM {{ref('prep_flights')}}
    GROUP BY origin, dest
)
SELECT o.city AS origin_city
    ,o.country AS origin_country
    ,o.name AS origin_name
    ,d.city AS dest_city
    ,d.country AS dest_country
    ,d.name AS dest_name
    ,r.*
FROM route_stats r
LEFT JOIN {{ref('prep_airports')}} o ON r.origin = o.faa
LEFT JOIN {{ref('prep_airports')}} d ON r.dest = d.faa
ORDER BY r.total_flights DESC
