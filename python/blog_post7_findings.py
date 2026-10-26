
from pathlib import Path
import pandas as pd


ROOT = Path(__file__).resolve().parents[1]

DATA_FILE = (
    ROOT / "data" / "derived" / "blog7_world_bank.csv"
)

OUTPUT_FILE = (
    ROOT / "data" / "derived" / "blog7_convergence_summary.csv"
)


data = pd.read_csv(DATA_FILE)

# Keep countries with observations in both
# 2000 and 2023.

data_2000 = (
    data[data["year"] == 2000][
        [
            "country_code",
            "country",
            "gdp_per_capita",
            "life_expectancy",
        ]
    ]
    .rename(columns={
        "gdp_per_capita": "gdp_2000",
        "life_expectancy": "life_2000",
    })
)

data_2023 = (
    data[data["year"] == 2023][
        [
            "country_code",
            "life_expectancy",
        ]
    ]
    .rename(columns={
        "life_expectancy": "life_2023",
    })
)

pairs = data_2000.merge(
    data_2023,
    on="country_code",
    how="inner",
    validate="one_to_one",
)

pairs["life_change"] = (
    pairs["life_2023"] - pairs["life_2000"]
)

print("Countries with data in both years:", len(pairs))



# Rank countries by GDP per capita in 2000.
# The income groups remain fixed afterward.

pairs = pairs.sort_values(
    ["gdp_2000", "country_code"]
).reset_index(drop=True)

quartile_size = len(pairs) // 4

poor = pairs.head(quartile_size).copy()
rich = pairs.tail(quartile_size).copy()

print("Countries in each group:", quartile_size)


summary = pd.DataFrame([
    {
        "group": "Bottom 25% by 2000 GDP",
        "countries": len(poor),
        "life_2000": poor["life_2000"].mean(),
        "life_2023": poor["life_2023"].mean(),
        "life_change": poor["life_change"].mean(),
    },
    {
        "group": "Top 25% by 2000 GDP",
        "countries": len(rich),
        "life_2000": rich["life_2000"].mean(),
        "life_2023": rich["life_2023"].mean(),
        "life_change": rich["life_change"].mean(),
    },
])

# Calculate life expectancy gaps.

gap_2000 = (
    rich["life_2000"].mean()
    - poor["life_2000"].mean()
)

gap_2023 = (
    rich["life_2023"].mean()
    - poor["life_2023"].mean()
)

gap_change = gap_2023 - gap_2000




print("LIFE EXPECTANCY COMPARISON")


print(
    summary.to_string(
        index=False,
        float_format=lambda x: f"{x:.2f}"
    )
)


print("GAP BETWEEN RICH AND POOR GROUPS")

print(f"Gap in 2000: {gap_2000:.2f} years")
print(f"Gap in 2023: {gap_2023:.2f} years")
print(f"Change in gap: {gap_change:+.2f} years")

if gap_change < 0:
    print("\nThe gap NARROWED between 2000 and 2023.")
elif gap_change > 0:
    print("\nThe gap WIDENED between 2000 and 2023.")
else:
    print("\nThe gap was unchanged.")




print("FIVE LARGEST LIFE EXPECTANCY GAINS")


print(
    pairs.nlargest(5, "life_change")[
        ["country", "life_2000", "life_2023", "life_change"]
    ].to_string(
        index=False,
        float_format=lambda x: f"{x:.2f}"
    )
)


print("FIVE SMALLEST CHANGES")


print(
    pairs.nsmallest(5, "life_change")[
        ["country", "life_2000", "life_2023", "life_change"]
    ].to_string(
        index=False,
        float_format=lambda x: f"{x:.2f}"
    )
)


OUTPUT_FILE.parent.mkdir(
    parents=True,
    exist_ok=True
)

summary.to_csv(OUTPUT_FILE, index=False)

print("\nSaved summary to:")
print(OUTPUT_FILE.resolve())
