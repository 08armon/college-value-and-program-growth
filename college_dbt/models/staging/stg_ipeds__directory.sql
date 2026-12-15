-- stg_ipeds__directory
-- One row per school from the IPEDS Directory file (hd2024).
-- IPEDS uses negative codes for missing values: -1 not reported, -2 not applicable,
-- -3 not available. They become NULL here so they never count as real categories.

with source as (

    select * from {{ source('raw', 'ipeds_directory') }}

),

typed as (

    select
        try_cast(UNITID as integer)     as unitid,
        INSTNM                          as institution_name,
        CITY                            as city,
        STABBR                          as state,
        try_cast(SECTOR as integer)     as sector,          -- 1-3 = four-year public / nonprofit / for-profit
        try_cast(CONTROL as integer)    as control_code,    -- 1 public, 2 private nonprofit, 3 private for-profit
        try_cast(LOCALE as integer)     as locale_code,     -- 11-13 city, 21-23 suburb, 31-33 town, 41-43 rural
        try_cast(INSTSIZE as integer)   as size_category,   -- 1 under 1,000 ... 5 20,000 and above
        try_cast(OBEREG as integer)     as region_code,     -- 0-9, labels in seeds/region_labels.csv
        try_cast(CYACTIVE as integer)   as active_status,   -- 1 = active this year
        try_cast(LATITUDE as double)    as latitude,
        try_cast(LONGITUD as double)    as longitude        -- IPEDS spells it LONGITUD
    from source

)

select
    unitid,
    institution_name,
    city,
    state,
    case when sector        < 0 then null else sector        end as sector,
    case when control_code  < 0 then null else control_code  end as control_code,
    case when locale_code   < 0 then null else locale_code   end as locale_code,
    case when size_category < 0 then null else size_category end as size_category,
    region_code,
    active_status,
    latitude,     -- negative longitudes are real (west of Greenwich), so these are left as they are
    longitude
from typed
