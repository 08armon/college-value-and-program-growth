-- stg_scorecard__fields
-- One row per school x field of study (4-digit CIP 2020 code) x credential level,
-- from the College Scorecard most recent field-of-study file. No filters, no joins.
-- Earnings are in 2024 dollars, for federal-aid recipients working and not enrolled.

with source as (

    select * from {{ source('raw', 'scorecard_fields') }}

)

select
    -- unitid is empty on some rows: those programs are reported for a whole school
    -- system (its 6-digit OPE ID) rather than one campus. They are kept, because they
    -- still count toward national figures by field; school-level joins leave them out.
    try_cast(UNITID as integer)                 as unitid,
    OPEID6                                      as opeid6,
    INSTNM                                      as institution_name,

    -- Four-digit field code as text, e.g. '2601'. lpad restores a dropped leading
    -- zero ('101' -> '0101') so the codes always match the IPEDS ones.
    lpad(trim(CIPCODE), 4, '0')                 as cip4,
    CIPDESC                                     as cip_title,

    try_cast(CREDLEV as integer)                as credential_level,   -- 3 = bachelor's
    CREDDESC                                    as credential_name,

    try_cast(IPEDSCOUNT2 as integer)            as graduates,          -- all awards, 2023-24

    try_cast(EARN_MDN_1YR as double)            as earnings_1yr,
    try_cast(EARN_MDN_4YR as double)            as earnings_4yr,
    try_cast(EARN_MDN_5YR as double)            as earnings_5yr,
    try_cast(EARN_MDN_7YR as double)            as earnings_7yr,

    -- Graduates whose 5-year earnings were measured: the weight for earnings_5yr
    try_cast(EARN_COUNT_WNE_5YR as integer)     as earners_5yr,

    try_cast(DEBT_ALL_STGP_EVAL_MDN as double)  as median_debt

from source
