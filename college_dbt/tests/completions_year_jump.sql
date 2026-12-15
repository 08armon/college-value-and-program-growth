-- Fails if total bachelor's first majors change by more than 15% from one year to
-- the next. National totals move slowly (a few percent a year), so a big jump
-- points to a missing, partial or duplicated file rather than a real change.
-- Returns the years with a jump.

with totals as (

    select year, sum(awards) as awards
    from {{ ref('int_completions') }}
    group by year

),

with_prior as (

    select
        year,
        awards,
        lag(awards) over (order by year) as prior_awards
    from totals

)

select
    year,
    awards,
    prior_awards,
    round(awards / prior_awards - 1, 3) as change
from with_prior
where prior_awards is not null
  and abs(awards / prior_awards - 1) > 0.15
