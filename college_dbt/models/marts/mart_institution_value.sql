-- mart_institution_value
-- One row per school (operating, mainly bachelor's). Compares each school with
-- similar schools instead of ranking all schools against each other, because raw
-- earnings rankings mostly reward selectivity and expensive locations.
--
-- Peer group = school type x selectivity band x size band
--   (e.g. 'Public | 2 Selective (25-59%) | 4 15,000+').
-- For each group: the median graduation rate, earnings and net price.
-- Graduation rate = all students, award within 8 years; earnings = graduates,
-- 4 years after completing (the measures collegescorecard.ed.gov shows).
-- For each school: how far it sits above or below its group's median.
--
-- Rules (state them in the README):
--   * A peer group needs at least 10 schools with both a graduation rate and
--     earnings; otherwise the comparison is not made.
--   * Outperforms peers  = graduation rate 5+ points AND earnings 10%+ above the median.
--   * Underperforms peers = graduation rate 5+ points AND earnings 10%+ below it.
--   * Medians include the school itself.
-- Every school stays in the table; peer_verdict says why a comparison is missing.

with schools as (

    select
        *,
        school_type || ' | ' || selectivity_band || ' | ' || size_band  as peer_group  -- NULL if any part is missing
    from {{ ref('int_institutions') }}

),

peers as (

    select
        peer_group,
        count(*)                                                                    as peer_count,
        count(*) filter (where graduation_rate is not null
                           and median_earnings is not null)                         as peers_with_outcomes,
        median(graduation_rate)                                                     as peer_graduation_rate,
        median(median_earnings)                                                     as peer_earnings,
        median(net_price)                                                           as peer_net_price
    from schools
    where peer_group is not null
    group by peer_group

),

compared as (

    select
        s.*,
        p.peer_count,
        p.peers_with_outcomes,
        p.peer_graduation_rate,
        p.peer_earnings,
        p.peer_net_price,
        coalesce(p.peers_with_outcomes, 0) >= 10                     as has_peer_group,

        -- gaps, only where the peer group is large enough
        case when coalesce(p.peers_with_outcomes, 0) >= 10
             then s.graduation_rate - p.peer_graduation_rate end      as graduation_gap,  -- 0.07 = 7 points higher
        case when coalesce(p.peers_with_outcomes, 0) >= 10
             then s.median_earnings / p.peer_earnings - 1 end         as earnings_gap,    -- 0.12 = 12% higher
        case when coalesce(p.peers_with_outcomes, 0) >= 10
             then s.net_price / p.peer_net_price - 1 end              as net_price_gap    -- -0.10 = 10% cheaper
    from schools s
    left join peers p using (peer_group)

)

select
    *,
    case
        when peer_group is null              then 'No peer group (missing size or type)'
        when not has_peer_group              then 'Peer group too small'
        when graduation_gap is null
          or earnings_gap is null            then 'Missing outcome data'
        when graduation_gap >= 0.05
         and earnings_gap   >= 0.10          then 'Outperforms peers'
        when graduation_gap <= -0.05
         and earnings_gap   <= -0.10         then 'Underperforms peers'
        else                                      'Close to peers'
    end as peer_verdict
from compared
