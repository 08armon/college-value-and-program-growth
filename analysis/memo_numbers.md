# Numbers for the findings memo

Written by `scripts/memo_numbers.py` from the dbt marts. Each section names the placeholders it fills in `analysis/findings_memo.md`. Percentages are rounded to one decimal; gaps are against the peer-group median.

## 1. Peer verdicts

Fills: [N_COMPARED] = Outperforms + Close to peers + Underperforms

| peer_verdict | colleges | pct |
|---|---|---|
| Close to peers | 1,205 | 62.3 |
| Outperforms peers | 244 | 12.6 |
| Underperforms peers | 216 | 11.2 |
| Missing outcome data | 172 | 8.9 |
| Peer group too small | 89 | 4.6 |
| No peer group (missing size or type) | 9 | 0.5 |

## 2. Outperformers by school type

Fills: [N_OUT], [N_OUT_CHEAPER] = Total row; [N_UNDER] = underperform total

| school_type_group | compared | outperform | outperform_and_cheaper | underperform |
|---|---|---|---|---|
| Private nonprofit | 1,019 | 173 | 34 | 158 |
| Public | 564 | 56 | 15 | 53 |
| Private for-profit | 82 | 15 | 2 | 5 |
| Total | 1,665 | 244 | 51 | 216 |

## 3. Outperformers that also cost less than their peers (top 10 by earnings gap)

Fills: [EX_1], [EX_2], [EX_3] = examples to name in Finding 1 (check they are well known and have a net price)

| institution_name | state | school_type | graduation_gap_pts | earnings_gap_pct | net_price | peer_net_price |
|---|---|---|---|---|---|---|
| Franklin W Olin College of Engineering | MA | Private nonprofit | 45 | 156 | 17,057 | 21,589 |
| Massachusetts Institute of Technology | MA | Private nonprofit | 5 | 124 | 14,815 | 25,793 |
| University of Providence | MT | Private nonprofit | 12 | 79 | 21,492 | 21,589 |
| Illinois Institute of Technology | IL | Private nonprofit | 9 | 53 | 22,443 | 26,827 |
| The Christ College of Nursing and Health Sciences | OH | Private nonprofit | 14 | 51 | 17,566 | 21,589 |
| University of Washington-Tacoma Campus | WA | Public | 22 | 46 | 11,900 | 13,866 |
| Notre Dame of Maryland University | MD | Private nonprofit | 8 | 45 | 17,297 | 20,714 |
| Nebraska Methodist College of Nursing & Allied Health | NE | Private nonprofit | 21 | 43 | 17,577 | 20,714 |
| Michigan Technological University | MI | Public | 12 | 41 | 13,446 | 14,825 |
| University of Washington-Bothell Campus | WA | Public | 21 | 38 | 13,802 | 14,825 |

## 4. Graduation rate by selectivity

Fills: [SEL_HIGH], [SEL_MID], [SEL_LESS] = median_graduation_pct

| selectivity_band | colleges_with_rate | median_graduation_pct |
|---|---|---|
| 1 Highly selective (<25%) | 89 | 91.7 |
| 2 Selective (25-59%) | 281 | 62.3 |
| 3 Less selective (60%+) | 1,178 | 59.0 |
| 4 Open or not reported | 326 | 44.3 |

## 5. Less-selective colleges that match selective ones

Fills: [N_MATCH], [N_LESS]

| less_selective_with_rate | at_or_above_selective_median | selective_median_pct |
|---|---|---|
| 1,178 | 473 | 62.3 |

## 6. Outcomes by share of students with Pell grants

Fills: [PELL_LOW], [PELL_HIGH] = median_earnings_gap_pct for the first and last bands

| pell_band | colleges | compared | median_earnings_gap_pct | median_graduation_gap_pts | outperform | underperform |
|---|---|---|---|---|---|---|
| 1 Under 25% | 401 | 326 | 5.9 | 4.9 | 89 | 21 |
| 2 25-39% | 648 | 587 | 0.1 | 1.5 | 89 | 36 |
| 3 40-54% | 513 | 480 | 0.1 | -2.1 | 51 | 66 |
| 4 55% and over | 363 | 296 | -10.4 | -8.3 | 15 | 93 |

## 7. National bachelor's degrees, first and last year

Fills: [DEG_START], [DEG_END], [DEG_CHANGE]

| first_year | last_year | bachelors_first | bachelors_last | pct_change |
|---|---|---|---|---|
| 2014 | 2024 | 1,893,179 | 1,974,834 | 4.3 |

## 8. Fields per quadrant

Fills: [N_FH] = 'Faster growth, higher pay' fields; [DEG_FH] = its degrees a year; [MED_EARN]

| quadrant | fields | degrees_per_year_2022_24 | median_growth_pct | median_earnings |
|---|---|---|---|---|
| Too small in 2014-2016 | 194 | 44,521 | -0.1 | 67,521 |
| Faster growth, higher pay | 57 | 655,285 | -0.1 | 67,521 |
| Slower growth, lower pay | 57 | 510,279 | -0.1 | 67,521 |
| Faster growth, lower pay | 35 | 447,383 | -0.1 | 67,521 |
| Slower growth, higher pay | 35 | 341,508 | -0.1 | 67,521 |

## 9. Largest faster-growing, higher-paid fields

Fills: [CS_GROWTH], [CS_EARN] = Computer Science row; [FIELD_1], [FIELD_2] = other examples

| field_name | field_family | degrees_2014_16 | degrees_2022_24 | growth_pct_a_year | earnings_5yr |
|---|---|---|---|---|---|
| Registered Nursing, Nursing Administration, Nursing Research and Clinical Nursing. | Health professions | 129,731 | 156,511 | 2.4 | 94,064 |
| Finance and Financial Management Services. | Business, management and marketing | 34,342 | 43,518 | 3.0 | 95,512 |
| Computer and Information Sciences, General. | Computer and information sciences | 23,159 | 43,119 | 8.1 | 103,266 |
| Computer Science. | Computer and information sciences | 16,075 | 42,355 | 12.9 | 126,302 |
| Marketing. | Business, management and marketing | 32,987 | 41,085 | 2.8 | 76,878 |
| Political Science and Government. | Social sciences | 35,774 | 36,538 | 0.3 | 71,669 |
| Mechanical Engineering. | Engineering | 26,954 | 33,987 | 2.9 | 97,951 |
| Business/Commerce, General. | Business, management and marketing | 23,999 | 24,823 | 0.4 | 69,383 |
| Electrical, Electronics, and Communications Engineering. | Engineering | 14,970 | 15,517 | 0.4 | 109,201 |
| Public Relations, Advertising, and Applied Communication. | Communication and journalism | 13,756 | 15,292 | 1.3 | 71,008 |

## 10. Fastest-growing fields (any pay)

Fills: context for Finding 2

| field_name | quadrant | degrees_2022_24 | growth_pct_a_year | earnings_5yr |
|---|---|---|---|---|
| Research and Experimental Psychology. | Faster growth, lower pay | 16,546 | 14.8 | 62,885 |
| Computer Science. | Faster growth, higher pay | 42,355 | 12.9 | 126,302 |
| Cognitive Science. | Faster growth, higher pay | 2,532 | 12.7 | 98,949 |
| Statistics. | Faster growth, higher pay | 4,271 | 11.5 | 105,234 |
| Real Estate. | Faster growth, higher pay | 1,450 | 11.5 | 95,503 |
| Management Sciences and Quantitative Methods. | Faster growth, higher pay | 10,909 | 11.2 | 90,301 |
| Human Biology. | Faster growth, higher pay | 1,875 | 11.2 | 75,473 |
| Multi-/Interdisciplinary Studies, General. | Faster growth, lower pay | 7,650 | 9.4 | 54,398 |
| Neurobiology and Neurosciences. | Faster growth, higher pay | 10,647 | 8.9 | 72,227 |
| Computer/Information Technology Administration and Management. | Faster growth, higher pay | 11,986 | 8.9 | 92,856 |

## 11. Fastest-shrinking fields

Fills: [DECLINE_1], [DECLINE_2]

| field_name | quadrant | degrees_2014_16 | degrees_2022_24 | growth_pct_a_year | earnings_5yr |
|---|---|---|---|---|---|
| Behavioral Sciences. | Slower growth, lower pay | 5,187 | 1,671 | -13.2 | 49,652 |
| Petroleum Engineering. | Slower growth, higher pay | 1,693 | 619 | -11.8 | 117,239 |
| Culinary Arts and Related Services. | Slower growth, lower pay | 1,253 | 487 | -11.1 | 47,770 |
| Communication, Journalism, and Related Programs, Other. | Slower growth, lower pay | 1,389 | 624 | -9.5 | 63,462 |
| Foods, Nutrition, and Related Services. | Slower growth, lower pay | 4,504 | 2,161 | -8.8 | 55,508 |
| Germanic Languages, Literatures, and Linguistics. | Slower growth, higher pay | 928 | 462 | -8.3 | 85,070 |
| Legal Support Services. | Slower growth, lower pay | 1,817 | 953 | -7.8 | 55,180 |
| Family and Consumer Sciences/Human Sciences, General. | Slower growth, lower pay | 3,695 | 1,952 | -7.7 | 52,241 |
| Specialized Sales, Merchandising and  Marketing Operations. | Slower growth, lower pay | 3,710 | 2,074 | -7.0 | 64,384 |
| Romance Languages, Literatures, and Linguistics. | Slower growth, lower pay | 9,999 | 5,683 | -6.8 | 61,174 |

## 12. New fields (under 100 degrees a year in 2014-16, 500+ in 2022-24)

Fills: [NEW_FIELDS]

| field_name | degrees_2014_16 | degrees_2022_24 | earnings_5yr |
|---|---|---|---|
| Data Science. | 0 | 1,341 |  |
| Data Analytics. | 0 | 1,138 |  |
| Human Computer Interaction. | 62 | 836 | 54,254 |
| Electrical and Computer Engineering. | 0 | 654 |  |

## 13. Field families: share of all bachelor's degrees, first vs last year (largest changes)

Fills: optional context for Finding 2

| field_family | pct_of_all_first_year | pct_of_all_last_year | change_pts |
|---|---|---|---|
| Computer and information sciences | 3.0 | 6.2 | 3.3 |
| Health professions | 10.7 | 12.8 | 2.1 |
| Social sciences | 7.5 | 6.1 | -1.4 |
| English language and literature | 2.7 | 1.6 | -1.1 |
| Engineering | 4.9 | 5.9 | 1.0 |
| Biological and biomedical sciences | 5.6 | 6.6 | 1.0 |
| Education | 5.3 | 4.5 | -0.8 |
| Communication and journalism | 4.7 | 3.9 | -0.8 |
| Homeland security, law enforcement and firefighting | 3.4 | 2.7 | -0.7 |
| Psychology | 6.3 | 6.9 | 0.7 |
