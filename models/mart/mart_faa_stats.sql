-- for each airport over all time
WITH departures AS (
    SELECT origin AS faa
        ,COUNT(DISTINCT dest) AS nunique_to                 -- unique departure connections
        ,COUNT(*) AS dep_planned
        ,SUM(cancelled) AS dep_cancelled
        ,SUM(diverted) AS dep_diverted
        ,COUNT(*) - SUM(cancelled) - SUM(diverted) AS dep_n_flights   -- actually occurred
        ,COUNT(DISTINCT tail_number) AS dep_nunique_tails
        ,COUNT(DISTINCT airline) AS dep_nunique_airlines
    FROM {{ref('prep_flights')}}
    GROUP BY origin
),
arrivals AS (
    SELECT dest AS faa
        ,COUNT(DISTINCT origin) AS nunique_from             -- unique arrival connections
        ,COUNT(*) AS arr_planned
        ,SUM(cancelled) AS arr_cancelled
        ,SUM(diverted) AS arr_diverted
        ,COUNT(*) - SUM(cancelled) - SUM(diverted) AS arr_n_flights
        ,COUNT(DISTINCT tail_number) AS arr_nunique_tails
        ,COUNT(DISTINCT airline) AS arr_nunique_airlines
    FROM {{ref('prep_flights')}}
    GROUP BY dest
),
total_stats AS (
    SELECT faa
        ,COALESCE(d.nunique_to, 0) AS nunique_to
        ,COALESCE(a.nunique_from, 0) AS nunique_from
        ,COALESCE(d.dep_planned, 0) + COALESCE(a.arr_planned, 0) AS total_planned
        ,COALESCE(d.dep_cancelled, 0) + COALESCE(a.arr_cancelled, 0) AS total_cancelled
        ,COALESCE(d.dep_diverted, 0) + COALESCE(a.arr_diverted, 0) AS total_diverted
        ,COALESCE(d.dep_n_flights, 0) + COALESCE(a.arr_n_flights, 0) AS total_flights
        ,ROUND((COALESCE(d.dep_nunique_tails, 0) + COALESCE(a.arr_nunique_tails, 0)) / 2.0, 1) AS avg_nunique_tails      -- optional
        ,ROUND((COALESCE(d.dep_nunique_airlines, 0) + COALESCE(a.arr_nunique_airlines, 0)) / 2.0, 1) AS avg_nunique_airlines  -- optional
    FROM departures d
    FULL JOIN arrivals a USING (faa)
)
SELECT ap.city
    ,ap.country
    ,ap.name
    ,t.*
FROM total_stats t
LEFT JOIN {{ref('prep_airports')}} ap USING (faa)
ORDER BY t.total_flights DESC
