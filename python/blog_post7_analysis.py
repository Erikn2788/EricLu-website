
from pathlib import Path
import requests
import pandas as pd


ROOT = Path(__file__).resolve().parents[1]

OUTPUT = (
    ROOT
    / "data"
    / "derived"
    / "blog7_world_bank.csv"
)

BASE_URL = "https://api.worldbank.org/v2"

INDICATORS = {
    "NY.GDP.PCAP.PP.KD": "gdp_per_capita",
    "SP.DYN.LE00.IN": "life_expectancy",
    "SP.POP.TOTL": "population",
}



def get_world_bank_data(url, params=None):
    """
    Download all pages from the World Bank API.
    """
    records = []
    page = 1

    while True:

        query = {
            "format": "json",
            "per_page": 20000,
            "page": page,
        }

        if params:
            query.update(params)

        response = requests.get(
            url,
            params=query,
            timeout=60
        )

        response.raise_for_status()

        result = response.json()

        if not isinstance(result, list) or len(result) < 2:
            raise RuntimeError(
                f"Unexpected API response: {result}"
            )

        metadata, values = result

        records.extend(values or [])

        if page >= int(metadata["pages"]):
            break

        page += 1

    return records



print("Downloading country information...")

countries = get_world_bank_data(
    f"{BASE_URL}/country"
)

country_info = pd.DataFrame([
    {
        "country_code": c["id"],
        "country": c["name"],
        "region": c["region"]["value"],
    }
    for c in countries
    if c["region"]["value"] != "Aggregates"
])

# Keep only actual country codes.
# This prevents duplicate empty country codes
# from causing errors during merging.

valid_country_codes = set(
    country_info["country_code"]
)

print(
    "Countries in country metadata:",
    len(country_info)
)



frames = []

for indicator, column in INDICATORS.items():

    print(f"\nDownloading {column}...")

    records = get_world_bank_data(
        f"{BASE_URL}/country/all/indicator/{indicator}",
        params={
            "date": "2000:2023"
        }
    )

    # Exclude regional and income-group
    # aggregates before merging.

    frame = pd.DataFrame([
        {
            "country_code": r["countryiso3code"],
            "year": int(r["date"]),
            column: r["value"],
        }
        for r in records
        if r["countryiso3code"] in valid_country_codes
    ])

    # Check that each country-year is unique.

    if frame.duplicated(
        subset=["country_code", "year"]
    ).any():
        raise ValueError(
            f"Duplicate country-year records in {column}"
        )

    frames.append(frame)

    print(
        f"Downloaded {column}: {len(frame)} rows"
    )



print("\nMerging indicators...")

data = frames[0]

for frame in frames[1:]:

    data = data.merge(
        frame,
        on=["country_code", "year"],
        how="outer",
        validate="one_to_one",
    )



data = data.merge(
    country_info,
    on="country_code",
    how="inner",
    validate="many_to_one",
)



print("\nCleaning data...")

# Remove missing values.

data = data.dropna(
    subset=[
        "gdp_per_capita",
        "life_expectancy",
        "population",
    ]
)

# Remove non-positive observations.

data = data[
    (data["gdp_per_capita"] > 0)
    & (data["life_expectancy"] > 0)
    & (data["population"] > 0)
].copy()

# Sort observations.

data = data.sort_values(
    ["year", "country"]
).reset_index(drop=True)



OUTPUT.parent.mkdir(
    parents=True,
    exist_ok=True
)

data.to_csv(
    OUTPUT,
    index=False
)




print("Data preparation complete")


print("\nTotal observations:", len(data))

print(
    "Number of countries:",
    data["country_code"].nunique()
)

print(
    "Year range:",
    data["year"].min(),
    "-",
    data["year"].max()
)

print("\nObservations by selected year:")

selected_years = [
    2000,
    2005,
    2010,
    2015,
    2020,
    2023,
]

print(
    data[
        data["year"].isin(selected_years)
    ]
    .groupby("year")["country_code"]
    .nunique()
)

print("\nMissing values:")

print(
    data[
        [
            "gdp_per_capita",
            "life_expectancy",
            "population",
        ]
    ].isna().sum()
)

print("\nFirst five rows:")

print(data.head())

print("\nSaved dataset to:")
print(OUTPUT.resolve())
