
from pathlib import Path
import pandas as pd
import matplotlib.pyplot as plt


ROOT = Path(__file__).resolve().parents[1]

DATA_FILE = ROOT / "data/derived/blog7_world_bank.csv"
SUMMARY_FILE = ROOT / "data/derived/blog7_convergence_summary.csv"

IMAGES = ROOT / "images"
IMAGES.mkdir(parents=True, exist_ok=True)



data = pd.read_csv(DATA_FILE)
summary = pd.read_csv(SUMMARY_FILE)

print("World Bank observations:", len(data))



groups = [
    "Bottom 25% by 2000 GDP",
    "Top 25% by 2000 GDP"
]

group_labels = [
    "Poorest quarter",
    "Richest quarter"
]

summary = summary.set_index("group").loc[groups]

life_2000 = summary["life_2000"].to_numpy()
life_2023 = summary["life_2023"].to_numpy()

fig, ax = plt.subplots(figsize=(10, 5.5))

positions = [0, 1]

bars_2000 = ax.barh(
    [p - 0.19 for p in positions],
    life_2000,
    height=0.34,
    label="2000",
    color="#6B8EAE"
)

bars_2023 = ax.barh(
    [p + 0.19 for p in positions],
    life_2023,
    height=0.34,
    label="2023",
    color="#E49B61"
)

ax.bar_label(
    bars_2000,
    fmt="%.1f",
    padding=5,
    fontsize=11
)

ax.bar_label(
    bars_2023,
    fmt="%.1f",
    padding=5,
    fontsize=11
)

ax.set_yticks(positions)
ax.set_yticklabels(group_labels, fontsize=12)
ax.invert_yaxis()

ax.set_xlim(0, 95)
ax.set_xlabel("Life expectancy at birth (years)")

ax.set_title(
    "The Life Expectancy Gap Narrowed",
    fontsize=17,
    fontweight="bold",
    pad=18
)

ax.legend(frameon=False, loc="lower right")
ax.spines[["top", "right"]].set_visible(False)

fig.text(
    0.5,
    0.01,
    "47 countries per group, classified by GDP per capita in 2000. "
    "Each country has equal weight.",
    ha="center",
    fontsize=9,
    color="dimgray"
)

fig.tight_layout(rect=[0, 0.04, 1, 1])

figure2 = IMAGES / "blog7_life_expectancy_groups.png"

fig.savefig(
    figure2,
    dpi=200,
    bbox_inches="tight"
)

plt.close(fig)

print("Figure 2 saved:", figure2.resolve())



# Match countries observed in both years.

d2000 = data[data["year"] == 2000][
    ["country_code", "country", "gdp_per_capita",
     "life_expectancy"]
].rename(columns={
    "gdp_per_capita": "gdp_2000",
    "life_expectancy": "life_2000"
})

d2023 = data[data["year"] == 2023][
    ["country_code", "life_expectancy"]
].rename(columns={
    "life_expectancy": "life_2023"
})

pairs = d2000.merge(
    d2023,
    on="country_code",
    validate="one_to_one"
)

pairs["life_change"] = (
    pairs["life_2023"] - pairs["life_2000"]
)

# Use the same income-group definition
# as blog_post7_findings.py.

pairs = pairs.sort_values(
    ["gdp_2000", "country_code"]
).reset_index(drop=True)

n = len(pairs) // 4

poor_codes = set(
    pairs.head(n)["country_code"]
)

rich_codes = set(
    pairs.tail(n)["country_code"]
)

pairs["income_group"] = "Middle countries"

pairs.loc[
    pairs["country_code"].isin(poor_codes),
    "income_group"
] = "Poorest quarter"

pairs.loc[
    pairs["country_code"].isin(rich_codes),
    "income_group"
] = "Richest quarter"

# Create the country-level scatterplot.

fig, ax = plt.subplots(figsize=(11, 6.5))

colors = {
    "Poorest quarter": "#D97745",
    "Middle countries": "#A6A6A6",
    "Richest quarter": "#3478A6"
}

for group in [
    "Middle countries",
    "Poorest quarter",
    "Richest quarter"
]:
    subset = pairs[
        pairs["income_group"] == group
    ]

    ax.scatter(
        subset["gdp_2000"],
        subset["life_change"],
        label=group,
        color=colors[group],
        s=42,
        alpha=0.75
    )

# Label a few countries discussed in the post.

for name in [
    "Malawi",
    "Rwanda",
    "West Bank and Gaza"
]:
    point = pairs[pairs["country"] == name]

    if not point.empty:
        row = point.iloc[0]

        ax.annotate(
            name,
            xy=(
                row["gdp_2000"],
                row["life_change"]
            ),
            xytext=(7, 8),
            textcoords="offset points",
            fontsize=10
        )

ax.set_xscale("log")

ax.axhline(
    0,
    color="gray",
    linestyle="--",
    linewidth=1
)

ax.set_xlabel(
    "GDP per capita in 2000 "
    "(PPP, constant 2021 international $, log scale)"
)

ax.set_ylabel(
    "Change in life expectancy, 2000–2023 (years)"
)

ax.set_title(
    "Which Countries Gained the Most Years?",
    fontsize=17,
    fontweight="bold",
    pad=18
)

ax.legend(
    title="Income rank in 2000",
    frameon=False
)

ax.grid(
    axis="y",
    alpha=0.2
)

ax.spines[["top", "right"]].set_visible(False)

fig.tight_layout()

figure3 = IMAGES / "blog7_country_gains.png"

fig.savefig(
    figure3,
    dpi=200,
    bbox_inches="tight"
)

plt.close(fig)

print("Figure 3 saved:", figure3.resolve())
print("Countries compared:", len(pairs))
print("Countries per extreme group:", n)
