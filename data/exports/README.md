# Tableau exports

CSV copies of the three dbt marts, written by `scripts/export_for_tableau.py` from `data/college.duckdb`. Tableau Public reads these files. Re-run the script after every `dbt build`. Empty cells are missing values (NULL).

## mart_institution_value.csv

1,935 rows, 41 columns.

| Column | Type |
|---|---|
| `unitid` | INTEGER |
| `institution_name` | VARCHAR |
| `city` | VARCHAR |
| `state` | VARCHAR |
| `control_code` | INTEGER |
| `predominant_degree` | INTEGER |
| `currently_operating` | INTEGER |
| `undergrad_enrollment` | INTEGER |
| `admission_rate` | DOUBLE |
| `sat_average` | DOUBLE |
| `cost_of_attendance` | DOUBLE |
| `net_price` | DOUBLE |
| `pell_share` | DOUBLE |
| `graduation_rate` | DOUBLE |
| `median_earnings` | DOUBLE |
| `graduation_rate_ftft_6yr` | DOUBLE |
| `graduation_rate_8yr_latest` | DOUBLE |
| `retention_rate` | DOUBLE |
| `median_earnings_10yr` | DOUBLE |
| `median_earnings_1yr` | DOUBLE |
| `median_earnings_5yr` | DOUBLE |
| `median_earnings_7yr` | DOUBLE |
| `median_debt` | DOUBLE |
| `region_code` | INTEGER |
| `locale_code` | INTEGER |
| `school_type` | VARCHAR |
| `region` | VARCHAR |
| `urbanicity` | VARCHAR |
| `size_band` | VARCHAR |
| `selectivity_band` | VARCHAR |
| `peer_group` | VARCHAR |
| `peer_count` | BIGINT |
| `peers_with_outcomes` | BIGINT |
| `peer_graduation_rate` | DOUBLE |
| `peer_earnings` | DOUBLE |
| `peer_net_price` | DOUBLE |
| `has_peer_group` | BOOLEAN |
| `graduation_gap` | DOUBLE |
| `earnings_gap` | DOUBLE |
| `net_price_gap` | DOUBLE |
| `peer_verdict` | VARCHAR |

## mart_program_growth.csv

378 rows, 16 columns.

| Column | Type |
|---|---|
| `cip4` | VARCHAR |
| `cip2` | VARCHAR |
| `field_family` | VARCHAR |
| `field_name` | VARCHAR |
| `awards_start` | DOUBLE |
| `awards_end` | DOUBLE |
| `years_between` | INTEGER |
| `total_change` | DOUBLE |
| `annual_growth_rate` | DOUBLE |
| `meets_size_threshold` | BOOLEAN |
| `earnings_5yr` | DOUBLE |
| `earners_5yr` | HUGEINT |
| `programs_with_earnings` | BIGINT |
| `median_growth` | DOUBLE |
| `median_earnings` | DOUBLE |
| `quadrant` | VARCHAR |

## mart_program_trend.csv

4,158 rows, 9 columns.

| Column | Type |
|---|---|
| `year` | INTEGER |
| `cip4` | VARCHAR |
| `cip2` | VARCHAR |
| `field_family` | VARCHAR |
| `field_name` | VARCHAR |
| `quadrant` | VARCHAR |
| `awards` | HUGEINT |
| `share_of_all_bachelors` | DOUBLE |
| `change_from_prior_year` | HUGEINT |
