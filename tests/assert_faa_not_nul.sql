select faa
from {{ ref('mart_selected_faa_stats_weather') }}
where faa is null