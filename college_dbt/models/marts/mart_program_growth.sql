-- mart_program_growth
-- One row per field of study (4-digit CIP 2020 code): how fast bachelor's degrees in
-- the field grew nationally from 2014 to 2024, and what its graduates earn.
--
-- Growth:   average yearly change between the first three years (2014-2016) and the
--           last three (2022-2024). Three-year averages stop one odd year dominating.
--           A year with no degrees in a field counts as zero.
-- Earnings: median earnings 5 years after graduation, averaged across schools and
--           weighted by the number of graduates whose earnings were measured
--           (Scorecard, bachelor's programs, 2024 dollars).
--
-- Family:   the field's 2-digit CIP family name from the cip2_families seed, for the
--           dashboard filter (e.g. '11' = Computer and information sciences).
--
-- Quadrant: each field compared with the median field on growth and on earnings.
--   "Faster" / "slower" and "higher" / "lower" are relative to that median, not good
--   or bad in themselves. Only fields with at least 500 degrees a year in 2014-2016
--   and earnings data get a quadrant; the others say why not. Fields that barely
--   existed in 2014-2016 (often new CIP 2020 codes) are "Too small in 2014-2016".

with yearly as (

    select cip4, any_value(cip2) as cip2, year, sum(awards) as awards
    from {{ ref('int_completions') }}
    group by cip4, year

),

span as (

    select min(year) as first_year, max(year) as last_year from yearly

),

growth as (

    select
        y.cip4,
        any_value(y.cip2)                                                            as cip2,
        coalesce(sum(y.awards) filter (where y.year <= s.first_year + 2), 0) / 3.0   as awards_start,   -- avg 2014-2016
        coalesce(sum(y.awards) filter (where y.year >= s.last_year - 2), 0) / 3.0    as awards_end,     -- avg 2022-2024
        any_value(s.last_year - s.first_year - 2)                                    as years_between   -- 2015 to 2023 = 8
    from yearly y
    cross join span s
    group by y.cip4

),

field_names as (

    select cip4, any_value(cip_title) as field_name
    from {{ ref('stg_scorecard__fields') }}
    where cip_title is not null
    group by cip4

),

earnings as (

    select
        cip4,
        sum(earnings_5yr * earners_5yr) / sum(earners_5yr)    as earnings_5yr,           -- weighted by measured graduates
        sum(earners_5yr)                                      as earners_5yr,
        count(*)                                              as programs_with_earnings
    from {{ ref('stg_scorecard__fields') }}
    where credential_level = 3            -- bachelor's
      and earnings_5yr is not null
      and earners_5yr > 0
    group by cip4

),

rated as (

    select
        g.cip4,
        g.cip2,
        f.field_family,
        n.field_name,
        g.awards_start,
        g.awards_end,
        g.years_between,
        g.awards_end / nullif(g.awards_start, 0) - 1                                  as total_change,        -- 0.25 = 25% more
        power(g.awards_end / nullif(g.awards_start, 0), 1.0 / g.years_between) - 1    as annual_growth_rate,  -- 0.03 = 3% a year
        g.awards_start >= 500                                                         as meets_size_threshold,
        e.earnings_5yr,
        e.earners_5yr,
        e.programs_with_earnings
    from growth g
    left join earnings e    using (cip4)
    left join field_names n using (cip4)
    left join {{ ref('cip2_families') }} f
        on lpad(f.cip2, 2, '0') = g.cip2     -- lpad: safe even if a leading zero was lost

),

medians as (

    select
        median(annual_growth_rate)  as median_growth,
        median(earnings_5yr)        as median_earnings
    from rated
    where meets_size_threshold
      and earnings_5yr is not null

)

select
    r.*,
    m.median_growth,
    m.median_earnings,
    case
        when not r.meets_size_threshold                          then 'Too small in 2014-2016'
        when r.earnings_5yr is null                              then 'No earnings data'
        when r.annual_growth_rate >= m.median_growth
         and r.earnings_5yr       >= m.median_earnings           then 'Faster growth, higher pay'
        when r.annual_growth_rate >= m.median_growth             then 'Faster growth, lower pay'
        when r.earnings_5yr       >= m.median_earnings           then 'Slower growth, higher pay'
        else                                                          'Slower growth, lower pay'
    end as quadrant
from rated r
cross join medians m
