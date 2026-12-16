-- stg_scorecard__institutions
-- One row per school from the College Scorecard most recent institution file,
-- with readable names and numeric types. No filters, no joins.
-- try_cast returns NULL for text such as 'PrivacySuppressed' or 'NULL'.
-- Earnings are in 2024 dollars, for federal-aid recipients working and not enrolled.
-- ACTCMMID is left out on purpose: its newest values are from fall 2021.
--
-- graduation_rate and median_earnings are the two measures collegescorecard.ed.gov
-- shows, and the ones the peer comparison uses:
--   * graduation_rate: all students (full- and part-time, first-time and transfer),
--     award within 8 years, pooled over two entering years (the _POOLED_SUPP
--     version, which the website shows). Covers online and adult-serving schools
--     that the first-time, full-time rate (C150_4) leaves blank or overstates.
--   * median_earnings: graduates only, 4 years after completing. Counting graduates
--     only keeps dropouts from lowering both measures in the peer verdict.
-- The older measures stay as extra columns.

with source as (

    select * from {{ source('raw', 'scorecard_institutions') }}

)

select
    try_cast(UNITID as integer)             as unitid,
    INSTNM                                  as institution_name,
    CITY                                    as city,
    STABBR                                  as state,
    try_cast(CONTROL as integer)            as control_code,         -- 1 public, 2 private nonprofit, 3 private for-profit
    try_cast(PREDDEG as integer)            as predominant_degree,   -- 3 = predominantly bachelor's
    try_cast(CURROPER as integer)           as currently_operating,  -- 1 = operating
    try_cast(LOCALE as integer)             as locale_code,          -- 11-13 city, 21-23 suburb, 31-33 town, 41-43 rural
    try_cast(REGION as integer)             as region_code,          -- 0-9, same codes as IPEDS OBEREG

    -- Size and admissions (fall 2024)
    try_cast(UGDS as integer)               as undergrad_enrollment,
    try_cast(ADM_RATE as double)            as admission_rate,       -- 0 to 1
    try_cast(SAT_AVG as double)             as sat_average,

    -- Cost and aid (2024-25)
    try_cast(COSTT4_A as double)            as cost_of_attendance,
    coalesce(try_cast(NPT4_PUB as double),
             try_cast(NPT4_PRIV as double)) as net_price,            -- public schools fill one column, private the other
    try_cast(PCTPELL as double)             as pell_share,           -- 0 to 1

    -- Outcomes used in the peer comparison (match collegescorecard.ed.gov)
    try_cast(OMAWDP8_ALL_POOLED_SUPP as double) as graduation_rate,  -- all students, award within 8 years, two entering years pooled, 0 to 1
    try_cast(MD_EARN_WNE_4YR as double)     as median_earnings,      -- graduates, 4 years after completion

    -- Other outcomes, kept for reference
    try_cast(C150_4 as double)              as graduation_rate_ftft_6yr, -- first-time full-time only, within 6 years
    try_cast(OMAWDP8_ALL as double)         as graduation_rate_8yr_latest, -- same as graduation_rate, latest entering year only
    try_cast(RET_FT4 as double)             as retention_rate,       -- first-year retention, fall 2023 starters
    try_cast(MD_EARN_WNE_P10 as double)     as median_earnings_10yr, -- everyone who entered (graduates or not), 10 years after entry
    try_cast(MD_EARN_WNE_1YR as double)     as median_earnings_1yr,  -- graduates, 1 year after completion
    try_cast(MD_EARN_WNE_5YR as double)     as median_earnings_5yr,  -- graduates, 5 years after completion
    try_cast(MD_EARN_WNE_7YR as double)     as median_earnings_7yr,  -- graduates, 7 years after completion
    try_cast(GRAD_DEBT_MDN as double)       as median_debt

from source
