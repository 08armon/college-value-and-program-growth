# Data sources

The raw files are not stored in this repository (they are large and published by the U.S. Department of Education). This page explains where each one comes from, which release the project uses, and where it goes. All of them are public-domain U.S. government data.

When every file is in place, `data/raw/` looks like this:

```
data/raw/
├── scorecard/
│   ├── Most-Recent-Cohorts-Institution.csv
│   └── Most-Recent-Cohorts-Field-of-Study.csv
├── ipeds/
│   ├── c2014_a_rv.csv … c2023_a_rv.csv     (final, revised files)
│   ├── c2024_a.csv                          (provisional)
│   ├── hd2024.csv
│   └── dictionaries/                        (Excel data dictionaries)
└── cip/
    └── Crosswalk2010to2020.csv
```

dbt reads these files where they are (`college_dbt/models/staging/_sources.yml`), so nothing needs to be imported by hand. File names may differ slightly between releases; the source definitions use wildcards (`Most-Recent-Cohorts-Institution*.csv`, `c20*_a*.csv`) to allow for that.

## 1. College Scorecard (download by hand)

**Release used:** November 2, 2026 (data dictionary dated October 15, 2026).

1. Go to [collegescorecard.ed.gov/data](https://collegescorecard.ed.gov/data/).
2. Download **Most Recent Institution-Level Data** (a zip of about 23 MB) and **Most Recent Data by Field of Study** (about 17 MB).
3. Unzip both into `data/raw/scorecard/`.
4. From the [data documentation page](https://collegescorecard.ed.gov/data/data-documentation/), download the **data dictionary** (`CollegeScorecardDataDictionary.xlsx`) if you want to look up field definitions.

The download links change with every release, which is why these files aren't fetched by script. If you use a newer release, check the [change log](https://collegescorecard.ed.gov/data/changelog/) for renamed or added fields and compare them with [field_reference.md](field_reference.md).

| File | One row per | Used for |
|---|---|---|
| `Most-Recent-Cohorts-Institution.csv` | school | cost, admissions, graduation rate, earnings, Pell share, type, region, locale |
| `Most-Recent-Cohorts-Field-of-Study.csv` | school × field × credential level | graduates' earnings by field (bachelor's level only) |

## 2. IPEDS Completions and Directory (download by script)

**Files used:** Completions `C2014_A` to `C2024_A` and Institutional Characteristics `HD2024`, from the [IPEDS Data Center](https://nces.ed.gov/ipeds/datacenter/DataFiles.aspx). `C2014_A`–`C2023_A` are final (their revised files end in `_rv`); `C2024_A` is provisional and may still be revised.

From the project folder, with the `college` environment active:

```bash
python scripts/download_data.py
```

The script finds the newest year IPEDS has published, downloads each year's zip and its data dictionary, keeps the revised (`_rv`) file where there is one, and saves everything with lowercase names in `data/raw/ipeds/`. Running it again skips files you already have.

**By hand instead:** in the IPEDS Data Center choose *Complete Data Files*, then for each year from 2014 to the newest, download the *Awards/degrees conferred by program (6-digit CIP code), award level, race/ethnicity, and gender* file (`C<year>_A`), plus `HD<year>` for the newest year. Unzip them into `data/raw/ipeds/` and rename the CSVs to lowercase (`c2014_a.csv`).

| File | One row per | Used for |
|---|---|---|
| `c<year>_a.csv` | school × field (6-digit CIP) × award level × major number | bachelor's first majors by field and year |
| `hd2024.csv` | school | region and locale where the Scorecard is blank |

## 3. CIP 2010 to CIP 2020 crosswalk (download by hand)

IPEDS changed its field-of-study codes with the 2019–20 Completions file. Earlier files use CIP 2010 codes, so the pipeline translates them with the official crosswalk.

1. Go to the [NCES CIP resources page](https://nces.ed.gov/ipeds/cipcode/resources.aspx?y=56).
2. Download the **CIP 2010 to CIP 2020 crosswalk** as a CSV file.
3. Save it as `data/raw/cip/Crosswalk2010to2020.csv`.

The CSV stores codes as Excel formulas such as `="01.0101"`; `stg_cip__crosswalk` removes the extra characters and keeps only 6-digit codes.

## Checking that everything arrived

From `college_dbt`, `dbt build` should end with `PASS=62 WARN=2 ERROR=0`. One custom test fails if any year's national total jumps by more than 15%, which catches a missing or partial Completions file. `python scripts/data_checks.py` then writes `analysis/data_checks.md`, where section 1 should show about 2 million bachelor's first majors every year.
