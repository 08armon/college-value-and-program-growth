-- mart_program_trend
-- One row per field of study (4-digit CIP 2020 code) per year, 2014-2024: national
-- bachelor's first majors, the field's share of all bachelor's degrees that year,
-- and the change from the year before. Feeds the line chart on dashboard page 2.
--
-- Every field has a row for every year: a year with no degrees shows 0 rather than
-- being missing, so lines in Tableau don't skip years.
-- field_family, field_name and quadrant come from mart_program_growth, so a field clicked on the
-- quadrant chart can filter this table by cip4.

with yearly as (

    select cip4, year, sum(awards) as awards
    from {{ ref('int_completions') }}
    group by cip4, year

),

grid as (

    -- every field x every year
    select f.cip4, y.year
    from (select distinct cip4 from yearly) f
    cross join (select distinct year from yearly) y

),

filled as (

    select
        g.cip4,
        g.year,
        coalesce(y.awards, 0) as awards
    from grid g
    left join yearly y
        on y.cip4 = g.cip4
       and y.year = g.year

)

select
    f.year,
    f.cip4,
    left(f.cip4, 2)                                                     as cip2,
    m.field_family,
    m.field_name,
    m.quadrant,
    f.awards,
    -- window functions: compare each row with others without collapsing rows
    f.awards / sum(f.awards) over (partition by f.year)                 as share_of_all_bachelors,   -- 0.05 = 5%
    f.awards - lag(f.awards) over (partition by f.cip4 order by f.year) as change_from_prior_year
from filled f
left join {{ ref('mart_program_growth') }} m
    on m.cip4 = f.cip4
