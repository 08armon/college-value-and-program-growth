# Data checks

Generated on December 16, 2026 by `scripts/data_checks.py` from the dbt marts.

## 1. National bachelor's first majors by year

Expected: about 2 million a year, changing by a few percent at most.

| year | bachelors | pct_change |
|---|---|---|
| 2014 | 1,893,179 |  |
| 2015 | 1,918,381 | 1.3 |
| 2016 | 1,944,403 | 1.4 |
| 2017 | 1,980,620 | 1.9 |
| 2018 | 2,008,283 | 1.4 |
| 2019 | 2,036,309 | 1.4 |
| 2020 | 2,061,059 | 1.2 |
| 2021 | 2,089,542 | 1.4 |
| 2022 | 2,036,336 | -2.5 |
| 2023 | 1,985,762 | -2.5 |
| 2024 | 1,974,834 | -0.6 |

## 2. Schools in scope and peer verdicts

Scope: currently operating schools that mainly award bachelor's degrees.

| school_type | schools | outperform | close_to_peers | underperform | not_compared |
|---|---|---|---|---|---|
| Private nonprofit | 1,197 | 173 | 688 | 158 | 178 |
| Public | 595 | 56 | 455 | 53 | 31 |
| Private for-profit | 143 | 15 | 62 | 5 | 61 |

| peer_verdict | schools | pct |
|---|---|---|
| Close to peers | 1,205 | 62.3 |
| Outperforms peers | 244 | 12.6 |
| Underperforms peers | 216 | 11.2 |
| Missing outcome data | 172 | 8.9 |
| Peer group too small | 89 | 4.6 |
| No peer group (missing size or type) | 9 | 0.5 |

## 3. Coverage: share of schools with each measure (%)

Missing values come from the source data (privacy suppression, test-optional schools, open admissions). Report these in the README's limitations.

| school_type | schools | graduation_rate | earnings | net_price | admission_rate | sat_average | pell_share |
|---|---|---|---|---|---|---|---|
| Private nonprofit | 1,197 | 97.2 | 88.1 | 91.2 | 83.0 | 49.5 | 99.3 |
| Public | 595 | 99.5 | 99.0 | 95.3 | 88.9 | 69.1 | 99.7 |
| Private for-profit | 143 | 83.2 | 91.6 | 76.9 | 39.9 | 2.8 | 100.0 |

## 4. Fields of study per quadrant

| quadrant | fields | degrees_per_year_2022_24 |
|---|---|---|
| Too small in 2014-2016 | 194 | 44,521.0 |
| Slower growth, lower pay | 57 | 510,279.0 |
| Faster growth, higher pay | 57 | 655,285.0 |
| Slower growth, higher pay | 35 | 341,508.0 |
| Faster growth, lower pay | 35 | 447,383.0 |

## 5. Spot-check list

The ten largest schools in scope. Compare two or three with their pages on https://collegescorecard.ed.gov/: graduation rate, earnings and net price should match.

| institution_name | state | undergrad_enrollment | graduation_rate_pct | median_earnings | net_price | peer_verdict |
|---|---|---|---|---|---|---|
| Southern New Hampshire University | NH | 163,164 | 36.5 | 67,139.0 | 36,764.0 | Peer group too small |
| Western Governors University | UT | 155,088 | 51.6 | 87,445.0 | 12,748.0 | Peer group too small |
| University of Phoenix-Arizona | AZ | 85,991 | 32.6 | 61,486.0 | 13,916.0 | Peer group too small |
| Grand Canyon University | AZ | 73,371 | 43.9 | 74,343.0 | 21,509.0 | Peer group too small |
| Arizona State University Campus Immersion | AZ | 64,674 | 68.4 | 66,968.0 | 14,694.0 | Close to peers |
| Texas A&M University-College Station | TX | 59,615 | 85.3 | 76,234.0 | 21,527.0 | Close to peers |
| University of Central Florida | FL | 59,146 | 72.8 | 61,355.0 | 11,516.0 | Underperforms peers |
| Arizona State University Digital Immersion | AZ | 53,782 | 41.8 | 66,968.0 | 11,594.0 | Close to peers |
| Liberty University | VA | 50,012 | 46.8 | 57,700.0 | 29,235.0 | Peer group too small |
| University of Maryland Global Campus | MD | 49,664 | 32.3 | 87,025.0 | 23,144.0 | Peer group too small |
