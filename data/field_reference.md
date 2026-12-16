# Field reference

Every source field this project uses, checked on December 11, 2026 against:

- the IPEDS data dictionaries for Completions `C2014_A` to `C2024_A` and Directory `HD2024` (saved by `scripts/download_data.py` in `data/raw/ipeds/dictionaries/`), plus the raw file `c2024_a.csv`;
- the College Scorecard data dictionary, `CollegeScorecardDataDictionary.xlsx`, released October 15, 2026.

All fields below are confirmed.

## Findings that affect the SQL

1. **IPEDS CSV files start with a byte-order mark.** `c2024_a.csv` begins with an invisible UTF-8 marker and is otherwise plain ASCII. Read the IPEDS files with DuckDB's default UTF-8 encoding, not `encoding='latin-1'`, which would turn the first column name into `ï»¿UNITID`.
2. **CIP codes keep their leading zeros in the raw files.** `CIPCODE` in `c2024_a.csv` is quoted text such as `"01.0999"`. Spreadsheet apps such as Excel and Numbers drop the zero when they open the file, but the file itself has it. Read every column as text (`all_varchar=true`) and the zero is kept.
3. **CIP 2020 codes start with the `C2020_A` file** (awards from July 2019 to June 2020). Files `C2014_A` to `C2019_A` use CIP 2010 codes, so `int_completions` translates files before 2020 with the crosswalk. The Scorecard field-of-study file also uses CIP 2020 codes.
4. **Bachelor's degrees are award level 5 in every year,** and the 2024 file contains only the 12 real award levels (about 308,000 rows, like earlier years). Filtering on `AWLEVEL = 5`, `MAJORNUM = 1` and `CIPCODE <> '99'` gives **1,974,834 bachelor's first majors for 2023–24**, in line with the expected 2 million. The 2023 and 2024 dictionaries also list subtotal codes (1, 12–15) in their summary tables, but these are not in the CSV.
5. **Release status.** `C2014_A` to `C2023_A` are final (their corrected files end in `_rv`). `C2024_A` is provisional (released September 2025) and may still be revised.
6. **Negative codes mean missing in `HD2024`:** -1 not reported, -2 not applicable, -3 not available. Turn them into NULL in staging.
7. **Region codes match** the `region_labels` seed (both IPEDS `OBEREG` and Scorecard `REGION` use the same 0–9 codes).
8. **Drop the ACT midpoint.** The newest `ACTCMMID` values are from fall 2021, three years older than `SAT_AVG` (fall 2024). Use `SAT_AVG` alone as the test-score measure.
9. **Weight field-of-study earnings by `EARN_COUNT_WNE_5YR`,** the number of graduates whose earnings were measured, rather than by `IPEDSCOUNT2` (all graduates in 2023–24, a different group).
10. **Pad Scorecard CIP codes to be safe.** Use `lpad(CIPCODE, 4, '0')` in `stg_scorecard__fields`, so the four-digit code matches the IPEDS one even if a leading zero is missing.
11. **Earnings are in 2024 dollars** and cover students who received federal aid and are working and not enrolled.

## IPEDS Completions (`C<year>_A`, 2014–2024)

One row per school × field × first or second major × award level.

| Field | Type | Values this project uses | Notes |
|---|---|---|---|
| `UNITID` | Number | School ID | Joins to the directory and Scorecard files |
| `CIPCODE` | Text, `xx.xxxx` | Six-digit field code, e.g. `26.0101`; `99` = grand total (exclude) | CIP 2010 in 2014–2019 files, CIP 2020 from 2020 |
| `MAJORNUM` | Number | 1 = first major (keep), 2 = second major | |
| `AWLEVEL` | Number | 5 = bachelor's degree | Other levels: 2, 3, 4, 6, 7, 8, 17, 18, 19, 20, 21 (and 1 before 2020) |
| `CTOTALT` | Number | Total awards | Columns starting with `X` (e.g. `XCTOTALT`) are imputation flags: ignore them |

## IPEDS Directory (`HD2024`)

| Field | Type | Codes | Notes |
|---|---|---|---|
| `UNITID` | Number | School ID | Primary key |
| `INSTNM`, `CITY`, `STABBR` | Text | Name, city, state | |
| `SECTOR` | Number | 1 public 4-year, 2 private nonprofit 4-year, 3 private for-profit 4-year; 4–9 two-year and shorter; 0 administrative unit; 99 unknown | |
| `CONTROL` | Number | 1 public, 2 private nonprofit, 3 private for-profit; -3 not available | |
| `LOCALE` | Number | 11–13 city, 21–23 suburb, 31–33 town, 41–43 rural; -3 not available | |
| `INSTSIZE` | Number | 1 under 1,000; 2 1,000–4,999; 3 5,000–9,999; 4 10,000–19,999; 5 20,000 and above; -1 not reported; -2 not applicable | |
| `OBEREG` | Number | 0 US service schools; 1 New England; 2 Mid East; 3 Great Lakes; 4 Plains; 5 Southeast; 6 Southwest; 7 Rocky Mountains; 8 Far West; 9 outlying areas | Matches the `region_labels` seed |
| `LATITUDE`, `LONGITUD` | Number | Decimal degrees | `LONGITUD` has no final E |
| `CYACTIVE` | Number | 1 active this year, 3 closed or out of scope | Optional extra filter |

## College Scorecard, institution file

"Data year" is the cohort or year the most recent file draws each field from.

| Field | Meaning | Codes | Data year |
|---|---|---|---|
| `UNITID` | School ID | | 2025–26 |
| `INSTNM`, `CITY`, `STABBR` | Name, city, state | | 2025–26 |
| `CONTROL` | Type of school | 1 public, 2 private nonprofit, 3 private for-profit | 2025–26 |
| `PREDDEG` | Predominant undergraduate degree | 0 not classified, 1 certificate, 2 associate's, **3 bachelor's**, 4 graduate only | 2024–25 |
| `CURROPER` | Currently operating | 1 operating, 0 not | As of August 27, 2026 |
| `LOCALE` | Urbanicity | 11–13 city, 21–23 suburb, 31–33 town, 41–43 rural | 2025–26 |
| `REGION` | Region | 0–9, same as IPEDS `OBEREG` | 2025–26 |
| `UGDS` | Degree/certificate-seeking undergraduates | | Fall 2024 |
| `ADM_RATE` | Admission rate | | Fall 2024 |
| `SAT_AVG` | Average SAT (equivalent) of admitted students | | Fall 2024 |
| `ACTCMMID` | ACT composite midpoint | | Fall 2021: **do not use** |
| `COSTT4_A` | Average cost of attendance | | 2024–25 |
| `NPT4_PUB`, `NPT4_PRIV` | Average net price, public / private | Combine into one column | 2024–25 |
| `PCTPELL` | Share of all undergraduates with a Pell grant | (`PCTPELL_DCS` = degree/certificate-seeking only) | 2024–25 |
| `OMAWDP8_ALL_POOLED_SUPP` | Share of all students (full- and part-time, first-time and transfer) with an award within 8 years, two entering years pooled | **Used as the graduation rate**; the rate collegescorecard.ed.gov shows. `OMAWDP8_ALL` = latest entering year only | Outcome Measures cohorts |
| `C150_4` | Graduation within 150% of normal time, four-year schools, first-time full-time students only | Kept for reference; blank or overstated at online schools | Students who started in 2019 |
| `RET_FT4` | First-year retention, full-time | | Fall 2023 starters |
| `GRAD_DEBT_MDN` | Median federal debt of completers | | Fiscal years 2024–2025 |
| `MD_EARN_WNE_P10` | Median earnings 10 years after entry | | Entered 2011–13, measured 2022–23 |
| `MD_EARN_WNE_1YR`, `_4YR`, `_5YR`, `_7YR` | Median earnings of graduates 1, 4, 5 and 7 years after completion | **`_4YR` is used as median earnings**, as on collegescorecard.ed.gov; 7-year added October 15, 2026 | Measured 2022–23 |

Values that fail privacy rules appear as the text `PrivacySuppressed`; `try_cast` in staging turns them into NULL.

Earnings come from federal loan and tax records, which are kept by 6-digit OPEID. Branches that share an OPEID (for example Arizona State University Campus Immersion and Digital Immersion) get the same earnings value.

## College Scorecard, field-of-study file

| Field | Meaning | Codes | Data year |
|---|---|---|---|
| `UNITID` | School ID | | 2024–25 |
| `CIPCODE` | Field of study, four digits, no decimal point (e.g. `2601`) | CIP 2020 | 2023–24 |
| `CIPDESC` | Field name | | CIP 2020 |
| `CREDLEV` | Credential level | 1 certificate, 2 associate's, **3 bachelor's**, 4 post-bacc certificate, 5 master's, 6 doctoral, 7 first professional, 8 graduate certificate | 2023–24 |
| `IPEDSCOUNT1`, `IPEDSCOUNT2` | Awards to all students | `IPEDSCOUNT1` = 2022–23, `IPEDSCOUNT2` = 2023–24 | |
| `EARN_MDN_1YR` | Median earnings 1 year after completion | Use this, not `EARN_MDN_HI_1YR` (an older cohort in 2020 dollars) | Measured 2022–23 |
| `EARN_MDN_4YR`, `EARN_MDN_5YR`, `EARN_MDN_7YR` | Median earnings 4, 5 and 7 years after completion | | Measured 2022–23 |
| `EARN_COUNT_WNE_5YR` | Graduates working and not enrolled 5 years after completion | Weight for `EARN_MDN_5YR` | Measured 2022–23 |
| `EARN_MDN_4YR_NAT` | National median for the same field and credential, 4 years after completion | Optional benchmark | Measured 2022–23 |
| `DEBT_ALL_STGP_EVAL_MDN` | Median Stafford and Grad PLUS debt borrowed at this school | | 2022–23 and 2023–24 |
