# College Value & Program Growth

**Which US colleges deliver strong outcomes for what they cost, and which fields of study are growing?**

This project compares **1,935 currently operating, mainly bachelor's-granting colleges** with similar schools on graduation, graduates' earnings and net price, and tracks **11 years of national bachelor's degrees by field (2014–2024)**. It is built as a tested SQL pipeline (DuckDB + dbt) over U.S. Department of Education data, with an interactive Tableau Public dashboard and a one-page findings memo for an academic planning office.

**[▶ Open the interactive dashboard](https://public.tableau.com/app/profile/armon.saeedvafa/viz/CollegeValueProgramGrowth/Value)** · [Findings memo](analysis/findings_memo.md) · [Data-quality report](analysis/data_checks.md)

**Tools:** SQL, DuckDB, dbt Core (dbt-duckdb), Python, Tableau Public

[![Value page of the dashboard](images/page1_value.png)](https://public.tableau.com/app/profile/armon.saeedvafa/viz/CollegeValueProgramGrowth/Value)

---

## Executive briefing

A 13-slide briefing for an academic planning office: four findings, the evidence behind each, three recommendations, limits and proposed next steps.

**[View the briefing (PDF)](presentation/College_Value_Program_Growth_Executive_Briefing.pdf)** · [Download the PowerPoint](presentation/College_Value_Program_Growth_Executive_Briefing.pptx)

## Key findings

1. **244 colleges beat similar schools on both graduation and earnings.** Each college is compared with schools of the same type, selectivity and size, rather than ranked against every other college. Of the 1,665 colleges with enough data and peers to compare, 244 (15%) outperform, 216 underperform and 1,205 are close to their peers. The 244 graduate students at least 5 points more often, and their graduates earn at least 10% more, than the median of their peer group. 51 of them also charge less than their peers, among them MIT, Michigan Technological University and the University of Washington's Tacoma and Bothell campuses. *(Dashboard: Value)*
2. **The largest earnings gaps belong to specialist schools.** Most of the top outperformers by earnings gap are health-science and engineering-focused institutions (for example Samuel Merritt University, Franklin W. Olin College of Engineering and Rush University). Peer groups built on type, selectivity and size don't account for program mix, so these gaps partly reflect what the schools teach. *(Value)*
3. **Bachelor's degrees are shifting toward computing.** About 2 million bachelor's first majors are awarded a year: 1.89 million in 2014, a peak of 2.09 million in 2021 and 1.97 million in 2024. Of the 184 fields large enough to compare and with earnings data, 57 grew faster than the median field and pay graduates more than the median of $67,521 five years after completing. Computer science grew faster than any other field awarding over 20,000 degrees a year, about 12.9% a year from 2014–16 to 2022–24 (from about 16,000 to 42,000 degrees a year), and its graduates earn about $126,000 five years out. Computing's share of all bachelor's degrees doubled, from 3.0% to 6.2%. Data science and data analytics, which had no degrees in 2014–16, now award over 1,100 each a year. *(Programs)*
4. **Only the most selective colleges stand far apart on graduation.** The median graduation rate is 92% at colleges admitting under 25% of applicants, but 62% at those admitting 25–59% and 59% at those admitting 60% or more. 473 of the 1,178 less-selective colleges (40%) graduate students at or above the selective median. *(Access)*
5. **Colleges serving the most low-income students trail their peers.** Where at least 55% of students receive Pell grants, the median college's graduates earn 10% less than its peer-group median and its graduation rate is 8 points lower; 93 of these colleges underperform their peers and 15 outperform. Where fewer than 25% do, graduates earn 6% more than the peer median. Peer groups don't adjust for students' incomes, so part of this gap reflects who colleges serve. *(Access)*

The [findings memo](analysis/findings_memo.md) turns these into recommendations for an academic planning office.

### The other dashboard pages

| Programs: growth vs earnings by field | Access: selectivity, Pell share and outcomes |
|---|---|
| [![Programs page](images/page2_programs.png)](https://public.tableau.com/app/profile/armon.saeedvafa/viz/CollegeValueProgramGrowth/Value) | [![Access page](images/page3_access.png)](https://public.tableau.com/app/profile/armon.saeedvafa/viz/CollegeValueProgramGrowth/Value) |

Click a field on the Programs page to see its yearly graduates; every page has filters, and an About page explains the method.

## How it works

```
College Scorecard CSVs ─┐
IPEDS Completions CSVs ─┼─► staging (5 views) ─► intermediate (2 views) ─► marts (3 tables) ─► CSV exports ─► Tableau Public
IPEDS Directory CSV ────┤        clean & type          filter & join          compare & rate
CIP 2010→2020 crosswalk ┘
                                 + 3 seed lookup tables, 51 data tests
```

![dbt lineage graph](images/dbt_lineage.png)

| Layer | Models | What happens |
|---|---|---|
| **Sources** | 5 raw CSV sources | Read straight from `data/raw/` by DuckDB; nothing is loaded by hand |
| **Staging** | `stg_scorecard__institutions`, `stg_scorecard__fields`, `stg_ipeds__completions`, `stg_ipeds__directory`, `stg_cip__crosswalk` | Readable names, numeric types, privacy-suppressed text turned into NULL, CIP codes padded so leading zeros survive |
| **Seeds** | `region_labels`, `control_labels`, `cip2_families` | Small lookup tables for code labels and field-family names |
| **Intermediate** | `int_institutions`, `int_completions` | Keeps operating, mainly bachelor's colleges; adds peer-group bands; keeps first majors only and translates pre-2020 field codes to CIP 2020 |
| **Marts** | `mart_institution_value`, `mart_program_growth`, `mart_program_trend` | Peer-group medians, gaps and verdicts; field growth, earnings and quadrants; a complete field × year grid for line charts |

**Testing.** `dbt build` runs 51 data tests: unique and not-null keys, accepted values for every category, and five custom checks. Those confirm that no rows are duplicated, that each school-field-year and field-year appears once, that the CIP 2010 → 2020 translation neither adds nor loses a single degree in any year, and that no national year-to-year total jumps by more than 15%. Two warnings are expected and documented: system-level Scorecard field rows without a school ID, and a handful of schools with no reported enrollment.

**Validation.** `scripts/data_checks.py` writes a [data-quality report](analysis/data_checks.md): national totals by year, verdict counts, how complete each measure is, and a spot-check list. The graduation rates, earnings and net prices of the largest schools were checked against their [collegescorecard.ed.gov](https://collegescorecard.ed.gov/) pages and match after rounding.

## Data

All data are public U.S. Department of Education releases. Raw files are not stored in this repository; [data/README.md](data/README.md) explains where to get each one.

| Source | Release | Used for |
|---|---|---|
| College Scorecard, institution file | November 2, 2026 | Cost, admissions, graduation rate, earnings, Pell share |
| College Scorecard, field-of-study file | November 2, 2026 | Graduates' earnings by field |
| IPEDS Completions (`C2014_A`–`C2024_A`) | 2014–2023 final, 2024 provisional | Bachelor's degrees by field and year |
| IPEDS Institutional Characteristics (`HD2024`) | 2024–25 | Region and locale where Scorecard is blank |
| NCES CIP 2010 → 2020 crosswalk | NCES | Consistent field codes across all 11 years |

Every field used is listed, with its codes and data year, in [data/field_reference.md](data/field_reference.md).

## Method and definitions

**Colleges**
- **Scope:** currently operating colleges whose predominant degree is the bachelor's (Scorecard `PREDDEG = 3`, `CURROPER = 1`).
- **Peer group:** school type (public, private nonprofit, private for-profit) × selectivity band (admission rate under 25%, 25–59%, 60% and over, open or not reported) × size band (undergraduates under 1,000, 1,000–4,999, 5,000–14,999, 15,000+).
- **Graduation rate:** share of *all* students (full- and part-time, first-time and transfer) who earned an award within 8 years, two entering years pooled (`OMAWDP8_ALL_POOLED_SUPP`). This is the rate collegescorecard.ed.gov shows. Unlike the first-time, full-time rate, it covers online and adult-serving colleges.
- **Median earnings:** graduates who received federal aid, 4 years after completing (`MD_EARN_WNE_4YR`), as on collegescorecard.ed.gov. Counting graduates only keeps dropouts from lowering both measures at once.
- **Net price:** average annual cost after grants and scholarships for students receiving federal aid.
- **Verdict:** *Outperforms peers* = graduation rate at least 5 points **and** earnings at least 10% above the peer-group median; *Underperforms peers* = at least 5 points **and** 10% below; *Close to peers* = everything in between. A comparison is made only when the peer group has at least 10 colleges with both measures; otherwise the verdict says why it is missing.

**Fields of study**
- **Degrees:** bachelor's **first majors** only, so double majors aren't counted twice, at the 4-digit CIP 2020 level. Files before 2019–20 are translated from CIP 2010 with the NCES crosswalk.
- **Growth:** average yearly change between the 2014–16 and 2022–24 averages. Three-year averages keep one unusual year from dominating.
- **Earnings:** median earnings 5 years after completing, averaged across schools and weighted by the number of graduates measured.
- **Quadrant:** each field compared with the median field on growth and on earnings. Only fields with at least 500 degrees a year in 2014–16 and earnings data are placed.

## Limitations

- Earnings cover only graduates who received federal aid. Small groups are suppressed for privacy, so some colleges and fields have no earnings or graduation rate and are excluded from comparisons.
- Branch campuses that share a federal ID (OPEID) share one earnings figure; for example, Arizona State University's campus and online units.
- Peer groups do not account for program mix: health-science and engineering schools show large earnings gaps against general universities.
- Average SAT scores are missing for many test-optional colleges, and the newest ACT data date from 2021, so neither is used to define peers.
- IPEDS 2024 completions are provisional and may be revised.
- These comparisons describe outcomes; they are a benchmark, not an estimate of what a college causes.

## How to run

Requires [conda](https://docs.conda.io/) (Miniconda is enough). From the project folder:

```bash
# 1. Create and activate the environment (Python 3.12, DuckDB, dbt Core 1.11, pandas)
conda env create -f environment.yml
conda activate college

# 2. Get the data: download the Scorecard files and the CIP crosswalk by hand (see data/README.md),
#    then download all IPEDS files by script
python scripts/download_data.py

# 3. Build and test the pipeline (expected: PASS=62 WARN=2 ERROR=0)
cd college_dbt
export DBT_PROFILES_DIR=.
dbt build
cd ..

# 4. Write the data-quality report, the dashboard exports and the memo numbers
python scripts/data_checks.py
python scripts/export_for_tableau.py
python scripts/memo_numbers.py
```

The database (`data/college.duckdb`) is rebuilt by `dbt build` and is not stored in the repository. The three CSVs in `data/exports/` are the exact files the dashboard uses, so anyone can open them without running the pipeline.

## Repository structure

```
college-value-and-program-growth/
├── README.md
├── environment.yml               conda environment (Python 3.12, DuckDB, dbt)
├── requirements.txt              the same packages for pip
├── LICENSE
├── scripts/
│   ├── download_data.py          downloads every IPEDS file into data/raw/ipeds/
│   ├── data_checks.py            writes analysis/data_checks.md
│   ├── export_for_tableau.py     writes the three marts to data/exports/
│   └── memo_numbers.py           writes analysis/memo_numbers.md
├── college_dbt/                  the dbt project (all the SQL)
│   ├── dbt_project.yml
│   ├── profiles.yml              connects dbt to data/college.duckdb
│   ├── seeds/                    region, school-type and field-family labels
│   ├── models/staging/           5 models + sources and tests
│   ├── models/intermediate/      2 models + tests
│   ├── models/marts/             3 final tables + tests
│   └── tests/                    5 custom data tests
├── data/
│   ├── README.md                 where each raw file comes from
│   ├── field_reference.md        every field used, with codes and data years
│   ├── raw/                      downloaded files (not uploaded)
│   └── exports/                  CSVs read by Tableau, with a column list
├── presentation/                executive briefing (PowerPoint and PDF)
├── analysis/
│   ├── findings_memo.md          one-page memo with recommendations
│   ├── data_checks.md            data-quality report
│   └── memo_numbers.md           every number cited in the memo
└── images/                       dashboard and lineage screenshots
```

## Author

**Armon Saeedvafa** · [LinkedIn](https://www.linkedin.com/in/armon-saeedvafa-08a74a405/) · [GitHub](https://github.com/08armon)

See also: [Chicago Traffic Crash Analysis](https://github.com/08armon/chicago-traffic-crash-analysis), a Python and geospatial project.
