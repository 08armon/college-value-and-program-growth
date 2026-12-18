"""Collect every number the findings memo needs and write them to analysis/memo_numbers.md.

It reads the three final tables (marts) from data/college.duckdb. Each section of the
output is labelled with the placeholders it fills in analysis/findings_memo.md,
for example [N_OUT] or [CS_GROWTH].

Run it from the project folder, with the college environment active, after `dbt build`:
    python scripts/memo_numbers.py
"""
from pathlib import Path

import duckdb

PROJECT = Path(__file__).resolve().parents[1]           # the project folder
DATABASE = PROJECT / "data" / "college.duckdb"          # built by dbt
OUTPUT = PROJECT / "analysis" / "memo_numbers.md"       # the numbers sheet this script writes

COMPARED = "('Outperforms peers', 'Close to peers', 'Underperforms peers')"   # verdicts that are real comparisons

PELL_BAND = """
    case
        when pell_share is null  then null
        when pell_share < 0.25   then '1 Under 25%'
        when pell_share < 0.40   then '2 25-39%'
        when pell_share < 0.55   then '3 40-54%'
        else                          '4 55% and over'
    end
"""

SECTIONS = [
    # ---------------------------------------------------------------- schools
    ("1. Peer verdicts", "[N_COMPARED] = Outperforms + Close to peers + Underperforms", """
        select peer_verdict, count(*) as colleges, round(100.0 * count(*) / sum(count(*)) over (), 1) as pct
        from mart_institution_value
        group by all
        order by colleges desc
    """),
    ("2. Outperformers by school type", "[N_OUT], [N_OUT_CHEAPER] = Total row; [N_UNDER] = underperform total", f"""
        select
            case when grouping(school_type) = 1 then 'Total' else school_type end           as school_type_group,
            count(*) filter (where peer_verdict in {COMPARED})                               as compared,
            count(*) filter (where peer_verdict = 'Outperforms peers')                       as outperform,
            count(*) filter (where peer_verdict = 'Outperforms peers' and net_price_gap < 0) as outperform_and_cheaper,
            count(*) filter (where peer_verdict = 'Underperforms peers')                     as underperform
        from mart_institution_value
        group by rollup (school_type)
        order by grouping(school_type), compared desc
    """),
    ("3. Outperformers that also cost less than their peers (top 10 by earnings gap)",
     "[EX_1], [EX_2], [EX_3] = examples to name in Finding 1 (check they are well known and have a net price)", """
        select
            institution_name,
            state,
            school_type,
            round(100 * graduation_gap) :: integer   as graduation_gap_pts,
            round(100 * earnings_gap)   :: integer   as earnings_gap_pct,
            round(net_price)            :: integer   as net_price,
            round(peer_net_price)       :: integer   as peer_net_price
        from mart_institution_value
        where peer_verdict = 'Outperforms peers'
          and net_price_gap < 0
        order by earnings_gap desc
        limit 10
    """),
    ("4. Graduation rate by selectivity", "[SEL_HIGH], [SEL_MID], [SEL_LESS] = median_graduation_pct", f"""
        select
            selectivity_band,
            count(graduation_rate)                       as colleges_with_rate,
            round(100 * median(graduation_rate), 1)      as median_graduation_pct
        from mart_institution_value
        group by all
        order by selectivity_band
    """),
    ("5. Less-selective colleges that match selective ones", "[N_MATCH], [N_LESS]", """
        with selective as (
            select median(graduation_rate) as benchmark
            from mart_institution_value
            where selectivity_band like '2%'
        )
        select
            count(graduation_rate)                                              as less_selective_with_rate,
            count(*) filter (where graduation_rate >= s.benchmark)              as at_or_above_selective_median,
            round(100 * any_value(s.benchmark), 1)                              as selective_median_pct
        from mart_institution_value, selective s
        where selectivity_band like '3%'
    """),
    ("6. Outcomes by share of students with Pell grants",
     "[PELL_LOW], [PELL_HIGH] = median_earnings_gap_pct for the first and last bands", f"""
        select
            {PELL_BAND}                                                           as pell_band,
            count(*)                                                              as colleges,
            count(earnings_gap)                                                   as compared,
            round(100 * median(earnings_gap), 1)                                  as median_earnings_gap_pct,
            round(100 * median(graduation_gap), 1)                                as median_graduation_gap_pts,
            count(*) filter (where peer_verdict = 'Outperforms peers')            as outperform,
            count(*) filter (where peer_verdict = 'Underperforms peers')          as underperform
        from mart_institution_value
        where pell_share is not null
        group by all
        order by pell_band
    """),
    # ---------------------------------------------------------------- programs
    ("7. National bachelor's degrees, first and last year", "[DEG_START], [DEG_END], [DEG_CHANGE]", """
        with totals as (select year, sum(awards) as bachelors from mart_program_trend group by year),
        ends as (select min(year) as y0, max(year) as y1 from totals)
        select
            e.y0                                                  as first_year,
            e.y1                                                  as last_year,
            round(f.bachelors) :: integer                         as bachelors_first,
            round(l.bachelors) :: integer                         as bachelors_last,
            round(100 * (l.bachelors / f.bachelors - 1), 1)       as pct_change
        from ends e
        join totals f on f.year = e.y0
        join totals l on l.year = e.y1
    """),
    ("8. Fields per quadrant", "[N_FH] = 'Faster growth, higher pay' fields; [DEG_FH] = its degrees a year; [MED_EARN]", """
        select
            quadrant,
            count(*)                                        as fields,
            round(sum(awards_end)) :: integer               as degrees_per_year_2022_24,
            round(100 * any_value(median_growth), 1)        as median_growth_pct,
            round(any_value(median_earnings)) :: integer    as median_earnings
        from mart_program_growth
        group by all
        order by fields desc, quadrant          -- quadrant breaks ties, so the order never changes
    """),
    ("9. Largest faster-growing, higher-paid fields", "[CS_GROWTH], [CS_EARN] = Computer Science row; [FIELD_1], [FIELD_2] = other examples", """
        select
            field_name,
            field_family,
            round(awards_start) :: integer               as degrees_2014_16,
            round(awards_end)   :: integer               as degrees_2022_24,
            round(100 * annual_growth_rate, 1)           as growth_pct_a_year,
            round(earnings_5yr) :: integer               as earnings_5yr
        from mart_program_growth
        where quadrant = 'Faster growth, higher pay'
        order by awards_end desc
        limit 10
    """),
    ("10. Fastest-growing fields (any pay)", "context for Finding 2", """
        select
            field_name,
            quadrant,
            round(awards_end) :: integer                 as degrees_2022_24,
            round(100 * annual_growth_rate, 1)           as growth_pct_a_year,
            round(earnings_5yr) :: integer               as earnings_5yr
        from mart_program_growth
        where meets_size_threshold
        order by annual_growth_rate desc
        limit 10
    """),
    ("11. Fastest-shrinking fields", "[DECLINE_1], [DECLINE_2]", """
        select
            field_name,
            quadrant,
            round(awards_start) :: integer               as degrees_2014_16,
            round(awards_end)   :: integer               as degrees_2022_24,
            round(100 * annual_growth_rate, 1)           as growth_pct_a_year,
            round(earnings_5yr) :: integer               as earnings_5yr
        from mart_program_growth
        where meets_size_threshold
        order by annual_growth_rate
        limit 10
    """),
    ("12. New fields (under 100 degrees a year in 2014-16, 500+ in 2022-24)", "[NEW_FIELDS]", """
        select
            field_name,
            round(awards_start) :: integer               as degrees_2014_16,
            round(awards_end)   :: integer               as degrees_2022_24,
            round(earnings_5yr) :: integer               as earnings_5yr
        from mart_program_growth
        where awards_start < 100 and awards_end >= 500
        order by awards_end desc
    """),
    ("13. Field families: share of all bachelor's degrees, first vs last year (largest changes)", "optional context for Finding 2", """
        with years as (select min(year) as y0, max(year) as y1 from mart_program_trend),
        shares as (
            select
                t.field_family,
                sum(t.awards) filter (where t.year = y.y0) / sum(sum(t.awards) filter (where t.year = y.y0)) over () as share_first,
                sum(t.awards) filter (where t.year = y.y1) / sum(sum(t.awards) filter (where t.year = y.y1)) over () as share_last
            from mart_program_trend t, years y
            group by t.field_family
        )
        select
            field_family,
            round(100 * share_first, 1)                      as pct_of_all_first_year,
            round(100 * share_last, 1)                       as pct_of_all_last_year,
            round(100 * (share_last - share_first), 1)       as change_pts
        from shares
        order by abs(share_last - share_first) desc
        limit 10
    """),
]


def table(con, sql):
    """Run a query and return it as a Markdown table."""
    result = con.execute(sql)
    headers = [column[0] for column in result.description]
    lines = ["| " + " | ".join(headers) + " |", "|" + "---|" * len(headers)]
    for row in result.fetchall():
        cells = []
        for header, value in zip(headers, row):
            if value is None:
                cells.append("")
            elif header in ("year", "first_year", "last_year"):
                cells.append(str(value))            # 2024, not 2,024
            elif isinstance(value, float):
                cells.append(f"{value:,.1f}")
            elif isinstance(value, int):
                cells.append(f"{value:,}")
            else:
                cells.append(str(value))
        lines.append("| " + " | ".join(cells) + " |")
    return "\n".join(lines)


def main():
    if not DATABASE.exists():
        raise SystemExit(f"{DATABASE} not found. Run `dbt build` in the college_dbt folder first.")

    con = duckdb.connect(str(DATABASE), read_only=True)
    parts = ["# Numbers for the findings memo",
             "Written by `scripts/memo_numbers.py` from the dbt marts. Each section names the "
             "placeholders it fills in `analysis/findings_memo.md`. Percentages are rounded to one decimal; "
             "gaps are against the peer-group median."]
    for title, fills, sql in SECTIONS:
        parts.append(f"## {title}\n\nFills: {fills}\n\n" + table(con, sql))

    OUTPUT.parent.mkdir(parents=True, exist_ok=True)
    OUTPUT.write_text("\n\n".join(parts) + "\n")
    print(f"Wrote {OUTPUT}")


if __name__ == "__main__":
    main()
