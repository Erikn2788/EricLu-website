
from pathlib import Path
import pandas as pd
import plotly.express as px



ROOT = Path(__file__).resolve().parents[1]

DATA_FILE = (
    ROOT / "data" / "derived" / "blog7_world_bank.csv"
)

OUTPUT_FILE = (
    ROOT / "images" / "blog7_income_life_expectancy.html"
)



data = pd.read_csv(DATA_FILE)

print("Total observations:", len(data))
print("Countries:", data["country_code"].nunique())



selected_years = [
    2000, 2005, 2010, 2015, 2020, 2023
]

plot_data = data[
    data["year"].isin(selected_years)
].copy()

# Plotly displays year labels more clearly as strings.
plot_data["year"] = plot_data["year"].astype(str)

year_order = [str(y) for y in selected_years]

# Keep the same axis limits across all years.
# Otherwise, changing years could make
# the visual comparison misleading.

x_min = plot_data["gdp_per_capita"].min() * 0.8
x_max = plot_data["gdp_per_capita"].max() * 1.2

y_min = max(
    0,
    plot_data["life_expectancy"].min() - 3
)

y_max = min(
    100,
    plot_data["life_expectancy"].max() + 3
)



fig = px.scatter(
    plot_data,

    x="gdp_per_capita",
    y="life_expectancy",

    color="region",
    size="population",
    size_max=50,

    hover_name="country",

    hover_data={
        "country_code": False,
        "gdp_per_capita": ":,.0f",
        "life_expectancy": ":.1f",
        "population": ":,",
        "region": False,
    },

    animation_frame="year",
    animation_group="country_code",

    log_x=True,

    range_x=[x_min, x_max],
    range_y=[y_min, y_max],

    category_orders={
        "year": year_order
    },

    labels={
        "gdp_per_capita": "GDP per capita (PPP, constant 2021 international $)",
        "life_expectancy": "Life expectancy (years)",
        "population": "Population",
        "region": "Region",
        "year": "Year",
    },

    title=(
        "Income and Life Expectancy Across Countries"
        " (2000–2023)"
    ),

    template="plotly_white",
    opacity=0.75,
    height=650,
)



fig.update_layout(
    title={
        "x": 0.5,
        "xanchor": "center",
    },

    legend={
        "title": {
            "text": "World Bank region"
        },
        "orientation": "h",
        "y": -0.35,
        "x": 0,
    },

    margin={
        "l": 70,
        "r": 35,
        "t": 80,
        "b": 100,
    },
)

fig.update_xaxes(
    title="GDP per capita (PPP, log scale)",
    tickformat="~s",
)

fig.update_yaxes(
    title="Life expectancy at birth (years)",
)



OUTPUT_FILE.parent.mkdir(
    parents=True,
    exist_ok=True
)

fig.write_html(
    str(OUTPUT_FILE),
    include_plotlyjs=True,
    full_html=True,
    auto_play=False,
)

print("\nInteractive chart completed.")
print("\nCountries by selected year:")

print(
    plot_data.groupby("year")["country_code"]
    .nunique()
    .reindex(year_order)
)

print("\nSaved to:")
print(OUTPUT_FILE.resolve())
