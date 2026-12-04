select *
from {{ref('mart_selected_faa_stats_weather')}}
where total_planned < 0 or total_cancelled < 0
