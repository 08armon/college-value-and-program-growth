-- stg_cip__crosswalk
-- The NCES crosswalk from CIP 2010 to CIP 2020 field codes, one row per old-new pair.
-- The CSV stores codes as Excel formulas such as ="01.0101"; the = and quote
-- characters are removed. Only six-digit codes (xx.xxxx) are kept: the crosswalk
-- also has two- and four-digit summary rows, and rows for deleted codes have no
-- valid new code.
--
-- If dbt says CIPCode2010 or CIPCode2020 does not exist, look at the crosswalk's
-- column names with the cip_crosswalk test from Part 3, Step 2 and change the two
-- names below to match.

with source as (

    select * from {{ source('raw', 'cip_crosswalk') }}

),

cleaned as (

    select
        trim(regexp_replace(CIPCode2010, '[="]', '', 'g'))  as cip2010,
        trim(regexp_replace(CIPCode2020, '[="]', '', 'g'))  as cip2020
    from source

)

select distinct cip2010, cip2020
from cleaned
where regexp_full_match(cip2010, '\d{2}\.\d{4}')
  and regexp_full_match(cip2020, '\d{2}\.\d{4}')
