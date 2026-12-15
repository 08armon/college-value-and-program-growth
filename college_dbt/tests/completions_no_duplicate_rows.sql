-- Fails if the same school, year, field, major and award level appears more than
-- once in the completions data: for example, if both c2019_a.csv and
-- c2019_a_rv.csv were in data/raw/ipeds and the same year was loaded twice.
-- Returns the duplicated rows; the test passes when it returns none.

select
    unitid,
    year,
    cip6,
    major_number,
    award_level,
    count(*) as copies
from {{ ref('stg_ipeds__completions') }}
group by all
having count(*) > 1
