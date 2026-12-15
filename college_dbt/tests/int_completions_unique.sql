-- Fails if int_completions has more than one row for the same school, year and field.
-- Each combination must appear once, because the model adds up awards per combination.

select
    unitid,
    year,
    cip4,
    count(*) as copies
from {{ ref('int_completions') }}
group by all
having count(*) > 1
