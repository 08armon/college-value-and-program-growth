"""Write a data-quality report on the dbt marts in data/college.duckdb to analysis/data_checks.md.

Sections:
  1. national bachelor's first majors by year;
  2. schools in scope and their peer verdicts;
  3. how many schools have each key measure, by type of school;
  4. fields of study per growth/earnings quadrant;
  5. the ten largest schools, for comparison with collegescorecard.ed.gov.
"""
from datetime import date
from pathlib import Path

import duckdb

PROJECT = Path(__file__).resolve().parents[1]
DATABASE = PROJECT / "data" / "college.duckdb"          # built by dbt
REPORT = PROJECT / "analysis" / "data_checks.md"


def table(con, sql):
    """Run a query and return it as a Markdown table."""
    result = con.execute(sql)
    headers = [column[0] for column in result.description]
    rows = result.fetchall()
    lines = ["| " + " | ".join(headers) + " |", "|" + "---|" * len(headers)]
    for row in rows:
        cells = []
        for header, value in zip(headers, row):
            if value is None:
                cells.append("")
            elif header == "year":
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
    sections = [f"# Data checks\n\nGenerated on {date.today():%B %d, %Y} by `scripts/data_checks.py` from the dbt marts."]

    sections.append("## 1. National bachelor's first majors by year\n\n"
                    "National totals are about 2 million a year and change by a few percent a year.\n\n" + table(con, """
        select
            year,
            sum(awards)                                                             as bachelors,
            round(100 * (sum(awards) / lag(sum(awards)) over (order by year) - 1), 1) as pct_change
        from mart_program_trend
        group by year
        order by year
    """))

    sections.append("## 2. Schools in scope and peer verdicts\n\n"
                    "Scope: currently operating schools that mainly award bachelor's degrees.\n\n" + table(con, """
        select
            school_type,
            count(*)                                                          as schools,
            count(*) filter (where peer_verdict = 'Outperforms peers')        as outperform,
            count(*) filter (where peer_verdict = 'Close to peers')           as close_to_peers,
            count(*) filter (where peer_verdict = 'Underperforms peers')      as underperform,
            count(*) filter (where peer_verdict not in ('Outperforms peers', 'Close to peers', 'Underperforms peers'))
                                                                              as not_compared
        from mart_institution_value
        group by all
        order by schools desc
    """) + "\n\n" + table(con, """
        select
            peer_verdict,
            count(*)                                            as schools,
            round(100.0 * count(*) / sum(count(*)) over (), 1)  as pct
        from mart_institution_value
        group by all
        order by schools desc
    """))

    sections.append("## 3. Coverage: share of schools with each measure (%)\n\n"
                    "Missing values come from the source data (privacy suppression, test-optional schools, "
                    "open admissions).\n\n" + table(con, """
        select
            school_type,
            count(*)                                            as schools,
            round(100.0 * count(graduation_rate)      / count(*), 1) as graduation_rate,
            round(100.0 * count(median_earnings)      / count(*), 1) as earnings,
            round(100.0 * count(net_price)            / count(*), 1) as net_price,
            round(100.0 * count(admission_rate)       / count(*), 1) as admission_rate,
            round(100.0 * count(sat_average)          / count(*), 1) as sat_average,
            round(100.0 * count(pell_share)           / count(*), 1) as pell_share
        from mart_institution_value
        group by all
        order by schools desc
    """))

    sections.append("## 4. Fields of study per quadrant\n\n" + table(con, """
        select quadrant, count(*) as fields, round(sum(awards_end)) as degrees_per_year_2022_24
        from mart_program_growth
        group by all
        order by fields desc, quadrant          -- quadrant breaks ties, so the order never changes
    """))

    sections.append("## 5. Spot-check list\n\n"
                    "The ten largest schools in scope, for comparison with their pages on "
                    "https://collegescorecard.ed.gov/.\n\n" + table(con, """
        select
            institution_name,
            state,
            undergrad_enrollment,
            round(100 * graduation_rate, 1)  as graduation_rate_pct,
            median_earnings,
            net_price,
            peer_verdict
        from mart_institution_value
        where undergrad_enrollment is not null
        order by undergrad_enrollment desc
        limit 10
    """))

    REPORT.parent.mkdir(parents=True, exist_ok=True)
    REPORT.write_text("\n\n".join(sections) + "\n")
    print(f"Wrote {REPORT}")


if __name__ == "__main__":
    main()
