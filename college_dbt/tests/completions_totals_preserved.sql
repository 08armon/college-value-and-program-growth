-- Fails if translating field codes (CIP 2010 -> CIP 2020) added or lost degrees.
-- For every year, total bachelor's first majors must be identical before
-- (stg_ipeds__completions) and after (int_completions) the translation.
-- Returns the years that differ.

with before_mapping as (

    select year, sum(awards) as awards
    from {{ ref('stg_ipeds__completions') }}
    where award_level = 5
      and major_number = 1
      and cip6 <> '99'
    group by year

),

after_mapping as (

    select year, sum(awards) as awards
    from {{ ref('int_completions') }}
    group by year

)

select
    coalesce(b.year, a.year)    as year,
    b.awards                    as awards_before,
    a.awards                    as awards_after
from before_mapping b
full outer join after_mapping a on a.year = b.year
where b.awards is distinct from a.awards
