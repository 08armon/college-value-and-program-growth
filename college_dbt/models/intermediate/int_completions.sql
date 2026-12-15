-- int_completions
-- Bachelor's degrees awarded, by school, field of study and year (2014-2024),
-- with every field on one code system (CIP 2020) so years can be compared.
--
-- Rules:
--   * award_level = 5      bachelor's degrees only
--   * major_number = 1     first majors only, so a double major is not counted twice
--   * cip6 <> '99'         drop the grand-total row each school reports
--   * Files before 2020 use CIP 2010 codes. They are translated with the NCES
--     crosswalk; a code that did not change (or is not in the crosswalk) keeps
--     its own value.
--   * When one old code split into several new ones, the awards go to the first
--     new code (min), so no degree is counted twice.

with bachelors as (

    select unitid, year, cip6, awards
    from {{ ref('stg_ipeds__completions') }}
    where award_level = 5
      and major_number = 1
      and cip6 <> '99'

),

crosswalk as (

    -- exactly one new code per old code
    select cip2010, min(cip2020) as cip2020
    from {{ ref('stg_cip__crosswalk') }}
    group by cip2010

),

mapped as (

    select
        b.unitid,
        b.year,
        b.awards,
        case
            when b.year < 2020 then coalesce(x.cip2020, b.cip6)
            else b.cip6
        end as cip6_2020
    from bachelors b
    left join crosswalk x
        on b.year < 2020
       and x.cip2010 = b.cip6

)

select
    unitid,
    year,
    replace(left(cip6_2020, 5), '.', '')    as cip4,     -- '26.0101' -> '2601' (matches the Scorecard code)
    left(cip6_2020, 2)                      as cip2,     -- broad family, e.g. '26' = Biological sciences
    sum(awards)                             as awards
from mapped
group by all
