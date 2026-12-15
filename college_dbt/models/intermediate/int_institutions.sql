-- int_institutions
-- The schools this project studies: currently operating schools that mainly award
-- bachelor's degrees. One row per school, with readable labels and the bands used
-- to build peer groups in mart_institution_value.
--
-- Labels come from the two seeds. Region and urbanicity come from the Scorecard
-- file, with the IPEDS directory filling any gaps.
-- The number at the start of each band ('1 ', '2 ', ...) keeps the bands in order
-- in Tableau.

with schools as (

    select * from {{ ref('stg_scorecard__institutions') }}
    where predominant_degree = 3        -- predominantly bachelor's-degree granting
      and currently_operating = 1       -- still operating

),

directory as (

    select unitid, region_code, locale_code
    from {{ ref('stg_ipeds__directory') }}

),

joined as (

    select
        s.*  exclude (region_code, locale_code),
        coalesce(s.region_code, d.region_code)  as region_code,
        coalesce(s.locale_code, d.locale_code)  as locale_code
    from schools s
    left join directory d using (unitid)

)

select
    j.*,
    c.control                                               as school_type,
    r.region,

    case
        when j.locale_code between 11 and 13 then 'City'
        when j.locale_code between 21 and 23 then 'Suburb'
        when j.locale_code between 31 and 33 then 'Town'
        when j.locale_code between 41 and 43 then 'Rural'
    end                                                     as urbanicity,

    case
        when j.undergrad_enrollment is null   then null
        when j.undergrad_enrollment < 1000    then '1 Under 1,000'
        when j.undergrad_enrollment < 5000    then '2 1,000-4,999'
        when j.undergrad_enrollment < 15000   then '3 5,000-14,999'
        else                                       '4 15,000+'
    end                                                     as size_band,

    case
        when j.admission_rate is null         then '4 Open or not reported'
        when j.admission_rate < 0.25          then '1 Highly selective (<25%)'
        when j.admission_rate < 0.60          then '2 Selective (25-59%)'
        else                                       '3 Less selective (60%+)'
    end                                                     as selectivity_band

from joined j
left join {{ ref('control_labels') }} c on c.control_code = j.control_code
left join {{ ref('region_labels') }}  r on r.region_code  = j.region_code
