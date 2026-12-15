-- stg_ipeds__completions
-- One row per school x field of study x first/second major x award level x year,
-- from the IPEDS Completions files (c2014_a ... c2024_a).
-- Staging only renames columns and converts types: no filters, no joins.
--
-- year = the academic year the awards were made in, taken from the file name:
-- c2024_a.csv holds awards from July 1, 2023 to June 30, 2024, so year = 2024.

with source as (

    select * from {{ source('raw', 'ipeds_completions') }}

)

select
    try_cast(UNITID as integer)                                         as unitid,
    try_cast(regexp_extract(filename, 'c(\d{4})_a', 1) as integer)      as year,

    -- Six-digit field code as text, e.g. '26.0101'. '99' is the grand-total row.
    -- lpad restores a leading zero if a file ever drops it ('1.0101' -> '01.0101').
    case
        when trim(CIPCODE) = '99' then '99'
        else lpad(trim(CIPCODE), 7, '0')
    end                                                                 as cip6,

    -- Older files store codes with a leading zero ('05'), the 2024 file without ('5').
    -- Converting to integers makes both equal 5 (bachelor's degree).
    try_cast(AWLEVEL as integer)                                        as award_level,
    try_cast(MAJORNUM as integer)                                       as major_number,   -- 1 = first major

    try_cast(CTOTALT as integer)                                        as awards

from source
