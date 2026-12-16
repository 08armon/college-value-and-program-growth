-- Fails if mart_program_trend has more than one row for the same field and year.

select
    cip4,
    year,
    count(*) as copies
from {{ ref('mart_program_trend') }}
group by all
having count(*) > 1
