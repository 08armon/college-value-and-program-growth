"""Download the IPEDS files for this project into data/raw/ipeds/.

What it downloads:
  - Completions (C<year>_A): degrees awarded, one file per year, from FIRST_YEAR
    up to the newest year IPEDS has published. The script finds that year itself.
  - Directory (HD<year>): one row per school, for that same newest year.
  - The data dictionary (an Excel file) for each of them, into data/raw/ipeds/dictionaries/.

How to run it (from the project folder, with the college environment active):
    python scripts/download_data.py

Running it again is safe: files you already have are skipped, so after an
interrupted run, just run it again.
"""
import datetime
import io
import sys
import zipfile
from pathlib import Path

import requests

PROJECT = Path(__file__).resolve().parents[1]           # the project folder (one level above scripts/)
RAW = PROJECT / "data" / "raw" / "ipeds"                # where the CSV files go
DICTIONARIES = RAW / "dictionaries"                     # where the Excel data dictionaries go
URL = "https://nces.ed.gov/ipeds/datacenter/data/{name}.zip"   # IPEDS address pattern for every file
FIRST_YEAR = 2014                                       # first completions year to download
LATEST_TO_TRY = datetime.date.today().year              # the script stops at the first year not yet published
HEADERS = {"User-Agent": "Mozilla/5.0 (college-value-and-program-growth download script)"}


def fetch_zip(name):
    """Return one IPEDS zip file as an open archive, or None if IPEDS has not published it."""
    response = requests.get(URL.format(name=name), headers=HEADERS, timeout=300)
    if response.status_code == 404:                     # no such file (year not published yet)
        return None
    response.raise_for_status()                         # any other error stops the script with a message
    try:
        return zipfile.ZipFile(io.BytesIO(response.content))
    except zipfile.BadZipFile:                          # IPEDS sometimes answers a missing file with a web page
        return None


def extract_lowercase(archive, folder):
    """Unzip every file into folder, with lowercase file names (the dbt sources expect c2014_a.csv)."""
    folder.mkdir(parents=True, exist_ok=True)
    for member in archive.namelist():
        if member.endswith("/"):                        # skip folder entries
            continue
        target = folder / Path(member).name.lower()
        target.write_bytes(archive.read(member))


def already_have(name):
    """True if this file's CSV is already in data/raw/ipeds/ (original or revised version)."""
    return any(RAW.glob(f"{name.lower()}*.csv"))


def download(name):
    """Download one IPEDS file and its dictionary. Return True if the file is on disk afterwards."""
    if already_have(name):
        print(f"  {name}: already downloaded, skipping")
        return True

    archive = fetch_zip(name)
    if archive is None:
        return False
    extract_lowercase(archive, RAW)

    # IPEDS sometimes publishes a corrected file whose name ends in _rv. Keep only that one,
    # so the same year is not counted twice.
    note = ""
    if (RAW / f"{name.lower()}_rv.csv").exists():
        (RAW / f"{name.lower()}.csv").unlink(missing_ok=True)
        note = " (revised version)"

    dictionary = fetch_zip(name + "_Dict")
    if dictionary is not None:
        extract_lowercase(dictionary, DICTIONARIES)
    else:
        note += " (no data dictionary found)"

    print(f"  {name}: downloaded{note}")
    return True


def main():
    RAW.mkdir(parents=True, exist_ok=True)

    print("Completions files, one per year:")
    years = []
    for year in range(FIRST_YEAR, LATEST_TO_TRY + 1):
        if download(f"C{year}_A"):
            years.append(year)
        else:
            print(f"  C{year}_A: not published yet, so {year - 1} is the newest year")
            break

    if not years:
        sys.exit(
            "\nNo completions files were downloaded. Open "
            "https://nces.ed.gov/ipeds/datacenter/DataFiles.aspx in your browser to check that "
            "the IPEDS site is working, then run this script again."
        )

    newest = years[-1]
    print("\nDirectory file, for the newest year:")
    if not download(f"HD{newest}"):
        print(f"  HD{newest}: not found. Check the IPEDS Complete Data Files page for the newest HD file.")

    csv_count = len(list(RAW.glob("*.csv")))
    print(f"\nDone: completions for {years[0]}-{newest} ({len(years)} years) and the directory file.")
    print(f"{csv_count} CSV files are in {RAW}")


if __name__ == "__main__":
    try:
        main()
    except requests.exceptions.SSLError:
        sys.exit(
            "\nSecure-connection (SSL) error. Some networks, often campus Wi-Fi, block this kind of "
            "download. Try another network (home Wi-Fi or a phone hotspot), then run the script again."
        )
    except requests.exceptions.RequestException as error:
        sys.exit(f"\nDownload failed: {error}\nCheck your internet connection and run the script again; "
                 "files already downloaded will be skipped.")
