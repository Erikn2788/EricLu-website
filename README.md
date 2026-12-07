
# Computational Methods for Economists

This repository contains my course website, blog posts, code, data-processing files, and visualizations for **Computational Methods for Economists**.

The website is built with Quarto and published through GitHub Pages.

## Blog Posts

| Post | Topic |
|---|---|
| Blog Post 1 | **What Does a p-Value Really Mean?** |
| Blog Post 2 | **What Skills Show Up Most in Data, AI, and ML Jobs?** |
| Blog Post 3 | **How Unequal Was the COVID-19 Unemployment Shock Across Education Groups?** |
| Blog Post 4 | **How Much Has the Federal Minimum Wage Lost in Purchasing Power?** |
| Blog Post 5 | **Where Is Poverty Concentrated in Pennsylvania?** |
| Blog Post 6 | **Matching Generations with SQL: How Much Does Income Persist Across Generations?** |
| Blog Post 7 | **Did Poorer Countries Catch Up in Life Expectancy Between 2000 and 2023?** |
| Blog Post 8 | **Does a 95% Confidence Interval Really Contain the Truth 95% of the Time?** |
| Blog Post 9 | **Does Tree Depth Matter for Stock Picking?** |
| Blog Post 10 | **Can Past Payment Behavior Predict Credit Card Default?** |
| Blog Post 11 | *To be added* |

## Repository Structure

```text
.
├── blog/
│   └── posts/
│       ├── post1/
│       ├── post2/
│       ├── post3/
│       ├── post4/
│       ├── post5/
│       ├── post6/
│       ├── post7/
│       ├── post8/
│       ├── post9/
│       ├── post10/
│       └── post11/
│
├── R/
│   └── R analysis and data-processing scripts
│
├── python/
│   └── Python analysis and data-processing scripts
│
├── data/
│   ├── raw/
│   │   └── original source data
│   └── derived/
│       └── cleaned or summarized data
│
├── images/
│   └── figures used in blog posts
│
├── results/
│   └── additional analysis outputs
│
├── docs/
│   └── rendered website files for GitHub Pages
│
├── README.md
└── _quarto.yml
```

The goal is to keep the code, data, and figures for each blog post organized and reproducible.

## General Replication Instructions

In general, each blog post can be reproduced by:

1. Clone or download this repository.
2. Open the RStudio project from the repository root.
3. Install the R or Python packages required by the relevant analysis script.
4. Obtain any external data that cannot be included directly in the repository.
5. Place raw data in `data/raw/` when required.
6. Run the corresponding analysis script in the `R/` or `python/` folder.
7. Render the Quarto website.

Derived datasets and figures are generated programmatically whenever possible.

---

## Blog Post 1

### What Does a p-Value Really Mean?

This post explains the interpretation of a p-value and some common misunderstandings surrounding statistical significance.

### Quarto Source

```text
blog/posts/post1/
```

---

## Blog Post 2

### What Skills Show Up Most in Data, AI, and ML Jobs?

Blog Post 2 analyzes job postings from the September 2026 Hacker News **"Who is hiring?"** thread to examine which technical skills appear most often in data, AI, and machine-learning jobs.

The analysis uses `rvest` to collect job-posting text, identifies Data, AI, and ML-related positions, and counts commonly mentioned technical skills.

### Data

The source data come from the September 2026 Hacker News **"Who is hiring?"** thread.

Raw webpage content is saved in:

```text
data/raw/
```

Cleaned job-posting data are stored in:

```text
data/derived/
```

### Replication

The main analysis script is:

```text
R/scrape_hn_jobs.R
```

From the project root, run:

```r
source("R/scrape_hn_jobs.R")
```

The script downloads the webpage, saves the raw HTML, filters relevant hiring posts, calculates skill frequencies, and generates the visualization used in the blog post.

### Quarto Source

```text
blog/posts/post2/
```

---

## Blog Post 3

### How Unequal Was the COVID-19 Unemployment Shock Across Education Groups?

Blog Post 3 uses **IPUMS Current Population Survey (CPS)** microdata to examine how unemployment changed across education groups before, during, and after the COVID-19 shock.

The analysis focuses on U.S. adults ages 25–64 and uses CPS sampling weights when calculating unemployment rates.

### Data

The analysis uses IPUMS CPS Basic Monthly Samples from **2015 through 2024**.

The main variables are:

```text
YEAR
MONTH
AGE
EDUC
EMPSTAT
LABFORCE
WTFINL
```

Raw IPUMS CPS microdata are not included in this public repository.

To reproduce the analysis, place the corresponding IPUMS `.xml` and `.dat.gz` files in:

```text
data/raw/
```

### Replication

The analysis script is:

```text
R/blog_post3_analysis.R
```

Run:

```r
source("R/blog_post3_analysis.R")
```

The script creates the education groups, calculates weighted unemployment rates, produces the derived monthly data, and generates all three figures used in the post.

Derived data:

```text
data/derived/unemployment_monthly.csv
```

Figures:

```text
images/figure1_unemployment_education_2015_2024.png
images/figure2_covid_monthly_unemployment.png
images/figure3_age_education_unemployment.png
```

### Quarto Source

```text
blog/posts/post3/
```

---

## Blog Post 4

### How Much Has the Federal Minimum Wage Lost in Purchasing Power?

Blog Post 4 uses FRED data to examine how the purchasing power of the U.S. federal minimum wage has changed over time.

The analysis compares the nominal federal minimum wage with an inflation-adjusted version expressed in 2024 dollars. It also calculates what the July 2009 minimum wage of $7.25 would be if it had continued to increase with CPI.

### Data

The analysis uses two monthly FRED series:

```text
FEDMINNFRWG
CPIAUCNS
```

The data are downloaded directly in R using the `fredr` package and the FRED API.

Raw data are saved as:

```text
data/raw/fred_federal_minimum_wage.csv
data/raw/fred_cpi.csv
```

The derived dataset is:

```text
data/derived/blog4_minimum_wage.csv
```

### Replication

The analysis script is:

```text
R/blog_post4_analysis.R
```

A FRED API key is required. It should be stored in the user's `.Renviron` file:

```text
FRED_API_KEY=YOUR_API_KEY
```

Then run:

```r
source("R/blog_post4_analysis.R")
```

The script downloads the FRED data, adjusts the minimum wage for inflation, calculates the July 2009 CPI counterfactual, and generates the three figures used in the post.

Figures:

```text
images/figure1_federal_minimum_wage.png
images/figure2_real_minimum_wage.png
images/figure3_minimum_wage_vs_inflation_path.png
```

### Quarto Source

```text
blog/posts/post4/
```

---

## Blog Post 5

### Where Is Poverty Concentrated in Pennsylvania?

Blog Post 5 uses Python and GIS data to examine geographic differences in poverty rates across Pennsylvania's 67 counties.

The analysis uses the 2024 American Community Survey (ACS) 5-year estimates, covering 2020–2024. County poverty rates are calculated using ACS table B17001 and matched to geographic boundaries using county GEOID.

The post includes a choropleth map showing the geographic distribution of poverty and a comparison of the 10 counties with the highest and lowest poverty rates.

### Data

The poverty data come from the U.S. Census Bureau's 2024 ACS 5-year estimates.

The main variables are:

```text
B17001_001E
B17001_002E
```

`B17001_001E` represents the population for whom poverty status is determined, while `B17001_002E` represents the population below the poverty line.

County poverty rates are calculated as the population below the poverty line divided by the population for whom poverty status is determined, multiplied by 100.

County boundary data come from the Census Bureau's 2024 cartographic boundary files.

Raw data are saved as:

```text
data/raw/acs_2024_pa_county_poverty.csv
data/raw/cb_2024_us_county_500k.zip
data/raw/county_boundaries_2024/
```

Derived data are saved as:

```text
data/derived/blog5_pa_county_poverty.csv
data/derived/blog5_pa_county_poverty.gpkg
```

Data sources:

- [2024 ACS 5-Year Data](https://api.census.gov/data/2024/acs/acs5)
- [ACS Table B17001](https://api.census.gov/data/2024/acs/acs5/groups/B17001.html)
- [2024 Census County Boundaries](https://www2.census.gov/geo/tiger/GENZ2024/shp/cb_2024_us_county_500k.zip)

### Replication

The analysis script is:

```text
python/blog_post5_analysis.py
```

The analysis requires the following Python packages:

```text
pandas
geopandas
matplotlib
requests
pyogrio
```

Install the required packages from the Terminal:

```bash
py -m pip install pandas geopandas matplotlib requests pyogrio
```

A free Census API key is required. In Git Bash, set the environment variable:

```bash
export CENSUS_API_KEY="YOUR_API_KEY"
```

Then run the script from the repository root:

```bash
py python/blog_post5_analysis.py
```

The script downloads the Census data, calculates county poverty rates, matches the data to geographic boundaries using GEOID, and generates the two figures used in the post.

Figures:

```text
images/blog5_pa_poverty_map.png
images/blog5_pa_poverty_ranking.png
```

### Quarto Source

```text
blog/posts/post5/
```

---

## Blog Post 6

### Matching Generations with SQL: How Much Does Income Persist Across Generations?

Blog Post 6 uses Python and SQL to study the relationship between mothers' earnings and their children's earnings as adults.

The analysis combines two longitudinal datasets from the National Longitudinal Surveys. Using SQLite, I matched mothers with their children, calculated earnings across multiple years, and estimated intergenerational earnings elasticity (IGE).

I compared estimates based on single-year earnings and multi-year average earnings. I also examined whether the estimated relationship changes with the child's age.

### Data

The analysis uses two datasets:

- **NLSY79:** Longitudinal data on the mothers.
- **NLSY79 Child and Young Adult (NLSCYA):** Longitudinal data on their biological children.

The selected survey years are:

| Dataset | Survey Years |
|---|---|
| NLSY79 | 1998, 2000, 2002, 2004 |
| NLSCYA | 2012, 2014, 2016, 2018, 2020 |

The main variables include individual IDs, mother IDs, age at interview, and annual wage and salary earnings.

The earnings data were adjusted to 2024 dollars using annual CPI-U values from the U.S. Bureau of Labor Statistics.

The full NLS public-use files are not included in this repository because of their size and to avoid redistributing individual-level survey data.

Data sources:

- [NLSY79](https://www.nlsinfo.org/content/cohorts/nlsy79)
- [NLSY79 Child and Young Adult](https://www.nlsinfo.org/content/cohorts/nlsy79-children)
- [NLS Investigator](https://www.nlsinfo.org/content/access-data-investigator)
- [BLS Consumer Price Index](https://www.bls.gov/cpi/)

### Replication

The data download script is:

```text
python/blog_post6_download.py
```

The main analysis script is:

```text
python/blog_post6_analysis.py
```

The required Python packages are `requests`, `pandas`, `numpy`, `matplotlib`, and `statsmodels`. The analysis also uses Python's built-in `sqlite3` library.

Install the required packages:

```bash
py -m pip install requests pandas numpy matplotlib statsmodels
```

**Step 1: Download the original NLS data.**

From the repository root, run:

```bash
py python/blog_post6_download.py
```

The download script retrieves the NLSY79 and NLSCYA public-use ZIP files and saves them in:

```text
data/raw/nlsy79_all_1979-2022.zip
data/raw/nlscya_all_1979-2020.zip
```

These archives contain the complete source data and may take some time to download and process.

**Step 2: Run the analysis.**

```bash
py python/blog_post6_analysis.py
```

The script extracts the required variables from the ZIP files, reshapes the longitudinal data, and uses SQL `JOIN`, `GROUP BY`, and `AVG()` operations to match mothers and children and calculate average earnings.

The analysis restricts the main sample to mother-child pairs with at least two positive earnings observations for each generation between ages 30 and 40.

The final matched sample contains **789 mother-child pairs from 620 mothers**.

The script then estimates two IGE regressions:

- Single-year earnings IGE: **0.2042**
- Multi-year average earnings IGE: **0.2498**

A separate age-interaction analysis examines whether the estimated IGE varies with the child's age. The interaction was not statistically significant (p = 0.7457).

Derived summary results:

```text
data/derived/blog6_ige_comparison.csv
data/derived/blog6_ige_by_age.csv
```

Figures:

```text
images/blog6_ige_comparison.png
images/blog6_ige_by_age.png
```

The analysis uses standard errors clustered by mother to account for multiple children from the same mother.

The reported results describe associations between mothers' and children's earnings, not causal effects.

### Quarto Source

```text
blog/posts/post6/
```

---

## Blog Post 7

### Did Poorer Countries Catch Up in Life Expectancy Between 2000 and 2023?

Blog Post 7 uses World Bank data and Plotly to examine whether countries that were poorer in 2000 caught up with richer countries in life expectancy by 2023.

The interactive scatterplot shows GDP per capita and life expectancy for individual countries across selected years. Two additional figures compare the poorest and richest groups and show changes in life expectancy for individual countries.

### Data

The analysis uses three indicators from the World Bank's World Development Indicators:

| Indicator | World Bank Code |
|---|---|
| GDP per capita, PPP (constant 2021 international dollars) | `NY.GDP.PCAP.PP.KD` |
| Life expectancy at birth | `SP.DYN.LE00.IN` |
| Total population | `SP.POP.TOTL` |

The cleaned data contain **4,721 country-year observations from 199 countries** between 2000 and 2023.

For the main comparison, I retained **191 countries** with valid data in both years, ranked them by GDP per capita in 2000, and compared the poorest 47 with the richest 47. The groups remain fixed over time, and each country receives equal weight.

The poorest group gained **9.79 years** of life expectancy on average, compared with **4.46 years** for the richest group. The difference between the groups narrowed from **21.37 years** to **16.04 years**.

Data sources:

- [World Bank — World Development Indicators](https://databank.worldbank.org/source/world-development-indicators)
- [World Bank API Documentation](https://datahelpdesk.worldbank.org/knowledgebase/articles/889392)

### Replication

The analysis uses Python and the `requests`, `pandas`, `plotly`, and `matplotlib` packages.

Install the required packages:

```bash
py -m pip install requests pandas plotly matplotlib
```

From the repository root, run the scripts in this order:

```bash
py python/blog_post7_analysis.py
py python/blog_post7_plot.py
py python/blog_post7_findings.py
py python/blog_post7_figures.py
```

The first script downloads and cleans the World Bank data. The second generates the interactive Plotly HTML chart. The third calculates the life expectancy comparison between income groups, and the fourth creates two static figures.

Derived data and summary results:

```text
data/derived/blog7_world_bank.csv
data/derived/blog7_convergence_summary.csv
```

Interactive visualization:

```text
images/blog7_income_life_expectancy.html
```

Static figures:

```text
images/blog7_life_expectancy_groups.png
images/blog7_country_gains.png
```

The Plotly HTML file needs to be included as a Quarto website resource so that the interactive chart works on GitHub Pages.

### Quarto Source

```text
blog/posts/post7/
```

---

## Blog Post 8

### Does a 95% Confidence Interval Really Contain the Truth 95% of the Time?

Blog Post 8 uses Python simulations to examine how bootstrap confidence intervals behave across repeated samples and how hypothesis testing works under the null hypothesis.

The post first constructs a 95% bootstrap confidence interval from one sample, then repeats the entire experiment to measure its coverage rate. A separate simulation shows the distribution of z-statistics under the null hypothesis, the rejection regions, and how to calculate a two-sided p-value.

### Data

This post uses simulated data rather than an external dataset.

Weekly working hours are generated from a normal distribution with the following parameters:

| Parameter | Value |
|---|---|
| Population mean | 40 hours |
| Population standard deviation | 8 hours |
| Sample size | 150 |
| Bootstrap resamples per sample | 1,000 |
| Coverage experiments | 1,000 |
| Null hypothesis simulations | 20,000 |
| Confidence level | 95% |
| Random seed | 2026 |

For the hypothesis-testing example, a separate sample is generated using a population mean of 41.2 hours. The null hypothesis is that the population mean equals 40 hours.

The simulation results were:

| Measure | Result |
|---|---|
| Initial sample mean | 40.527 |
| Bootstrap 95% confidence interval | [39.205, 41.857] |
| Confidence interval coverage rate | 94.50% |
| Intervals containing the true mean | 945 out of 1,000 |
| Rejection rate under the null hypothesis | 4.77% |
| Observed z-statistic | 2.152 |
| Simulated two-sided p-value | 0.0300 |

The coverage rate was close to the intended 95%, and the simulated rejection rate under the true null hypothesis was close to the 5% significance level.

### Replication

The main analysis script is:

```text
python/blog_post8_simulation.py
```

The analysis uses Python and the `numpy`, `pandas`, and `matplotlib` packages.

Install the required packages:

```bash
py -m pip install numpy pandas matplotlib
```

From the repository root, run:

```bash
py python/blog_post8_simulation.py
```

The script:

1. Generates a sample of 150 simulated observations and constructs a percentile bootstrap confidence interval using 1,000 resamples.
2. Repeats the sampling and bootstrap procedure 1,000 times to estimate confidence interval coverage.
3. Simulates 20,000 z-statistics under the null hypothesis and calculates the rejection rate and a two-sided Monte Carlo p-value.
4. Saves the results and generates the three figures used in the blog post.

A fixed random seed is used so the results can be reproduced.

Derived simulation results:

```text
data/derived/blog8_bootstrap_means.csv
data/derived/blog8_coverage_intervals.csv
data/derived/blog8_simulation_summary.csv
```

Figures:

```text
images/blog8_bootstrap_distribution.png
images/blog8_confidence_interval_coverage.png
images/blog8_null_hypothesis_test.png
```

The first figure shows the bootstrap distribution and the 95% percentile interval.

The second displays the first 80 confidence intervals from the coverage simulation and reports the coverage rate across all 1,000 experiments.

The third shows the simulated null distribution, the 5% rejection regions, and the tails used to calculate the observed p-value.

No external dataset or API key is required.

### Quarto Source

```text
blog/posts/post8/
```

---

## Blog Post 9

### Does Tree Depth Matter for Stock Picking?

Blog Post 9 compares three versions of the classroom XGBoost stock-return model. I kept the inputs and other model settings the same and tested maximum tree depths of 2, 5, and 8. Depth 5 was the classroom setting.

The depth-2 model had the lowest forecast error of the three, but predicting a 0% return still had the lowest error overall. In the same backtest, the depth-2 portfolio had the highest return after assumed trading costs.

### Data

The analysis uses daily Yahoo Finance price and volume data for the 95 stocks on the classroom list and for SPY, downloaded in R through `tidyquant`.

The analysis reads the saved price data from:

```text
data/raw/blog9_market_data.rds
```

The models use the same 33,725 training observations and 66,595 test observations. Test predictions start in January 2024. The portfolio comparison covers 37 holding periods from January 3, 2024, to October 22, 2026.

### Replication

The analysis script is:

```text
R/blog_post9_analysis.R
```

Install the required R packages if they are not already installed:

```r
install.packages(c("tidyverse", "slider", "tidymodels", "xgboost"))
```

Place the saved `.rds` file at the path listed above, then run the following from the repository root:

```r
source("R/blog_post9_analysis.R")
```

The script reads the saved data without downloading it again. It compares forecast errors against a 0% return forecast and backtests the portfolios against SPY using a cost of 0.10% per buy or sell.

Derived results:

```text
data/derived/blog9_prediction_results.csv
data/derived/blog9_portfolio_results.csv
```

Figure:

```text
images/blog9_stock_backtest.png
```

### Quarto Source

```text
blog/posts/post9/index.qmd
```

---

## Blog Post 10

### Can Past Payment Behavior Predict Credit Card Default?

Blog Post 10 uses R to compare logistic regression and random forest models for predicting whether a credit card customer will default in the following month.

The post also includes a simple baseline that always predicts no default. The main question is whether more flexible machine learning models can identify risky borrowers more effectively than a traditional statistical model.

One important finding is that prediction accuracy alone can be misleading when most customers do not default.

### Data

The analysis uses the **Default of Credit Card Clients** dataset from the UCI Machine Learning Repository.

The dataset contains **30,000 credit card customers in Taiwan in 2005**, with 23 predictor variables.

The predictors include credit limits, demographic information, repayment status, bill amounts, and previous payments.

The outcome variable indicates whether a customer defaulted in the following month.

There are no missing observations in the dataset.

The default rates are:

| Outcome | Percentage |
|---|---:|
| No default | 77.88% |
| Default | 22.12% |

Because most customers did not default, a model that always predicts no default would achieve approximately 78% accuracy without identifying any actual defaults.

The raw data are downloaded and processed using:

```text
R/blog_post10_data.R
```

The data files are saved as:

```text
data/raw/blog10_original.zip
data/raw/blog10_credit_default.csv
```

Data source:

[UCI Machine Learning Repository — Default of Credit Card Clients](https://archive.ics.uci.edu/dataset/350/default+of+credit+card+clients)

### Models and Evaluation

The analysis compares three approaches:

1. **Always predict no default:** A simple baseline.
2. **Logistic Regression:** A traditional statistical classification model.
3. **Random Forest:** An ensemble of decision trees that can capture nonlinear relationships.

The dataset was divided into an 80% training sample and a 20% test sample using stratified random sampling.

The final split contains:

| Sample | Observations | Default Rate |
|---|---:|---:|
| Training | 23,999 | 22.12% |
| Test | 6,001 | 22.13% |

The random forest uses 200 trees.

I tested combinations of:

```text
mtry = 4, 8, 12
min_n = 5, 20
```

Three-fold cross-validation was used on the training sample to choose the random forest parameters.

The selected parameters were:

```text
mtry = 4
min_n = 20
```

The test data were not used during hyperparameter selection.

### Results

Models were evaluated using accuracy, recall, ROC-AUC, and PR-AUC.

The out-of-sample results were:

| Model | Accuracy | Recall | ROC-AUC | PR-AUC |
|---|---:|---:|---:|---:|
| Always predict no default | 77.9% | 0.0% | 0.500 | — |
| Logistic Regression | 81.0% | 24.7% | 0.722 | 0.496 |
| Random Forest | **81.6%** | **38.6%** | **0.782** | **0.547** |

The random forest performed better than logistic regression across the reported metrics.

The difference in accuracy was relatively small, but the difference in recall was more noticeable. Using a 50% classification threshold, the random forest identified 38.6% of actual defaults, compared with 24.7% for logistic regression.

However, this also means the random forest missed approximately 61% of actual defaults.

The constant baseline's PR-AUC is not reported because its predictions do not distinguish between customers. The default prevalence of approximately 22% provides a useful reference level for precision-recall analysis.

### Feature Importance

I used permutation importance to examine which predictors contributed most to the random forest model.

The most important predictor was:

```text
PAY_0
```

This variable represents the most recent repayment status.

Other important variables included:

```text
BILL_AMT3
BILL_AMT2
BILL_AMT4
PAY_AMT1
PAY_2
```

These variables describe previous bill amounts, payments, and repayment history.

The findings suggest that recent payment behavior provides useful information for predicting default risk.

However, feature importance measures predictive usefulness rather than causal effects.

### Replication

The analysis uses R and the following packages:

```text
readxl
tidymodels
ranger
ggplot2
readr
```

Install the required packages if needed:

```r
install.packages(c(
  "readxl",
  "tidymodels",
  "ranger",
  "ggplot2",
  "readr"
))
```

**Step 1: Download and prepare the data.**

From the repository root, run:

```r
source("R/blog_post10_data.R")
```

The script downloads the original dataset from UCI, processes the Excel file, and saves the cleaned data as CSV.

**Step 2: Train and evaluate the models.**

```r
source("R/blog_post10_analysis.R")
```

The analysis uses the saved training/test split, performs cross-validation on the training sample, fits logistic regression and random forest models, and evaluates their predictions on the test sample.

The saved training/test split is:

```text
data/derived/blog10_data_split.rds
```

The model comparison and prediction outputs are:

```text
data/derived/blog10_model_comparison.csv
data/derived/blog10_predictions.csv
data/derived/blog10_random_forest_tuning.csv
```

The trained random forest is saved as:

```text
data/derived/blog10_random_forest_model.rds
```

**Step 3: Generate the visualizations.**

```r
source("R/blog_post10_visualization.R")
```

The visualization script uses the saved predictions and trained random forest to generate the ROC curves and permutation feature importance plot.

The feature importance results are saved as:

```text
data/derived/blog10_feature_importance.csv
```

Figures:

```text
images/blog10_roc_curve.png
images/blog10_feature_importance.png
```

The ROC figure compares the two machine learning models on the same test sample.

The feature importance figure shows the 12 most important variables identified by the random forest.

### Quarto Source

```text
blog/posts/post10/index.qmd
```

---

## Blog Post 11

### Topic

*To be added.*

### Data

*To be added.*

### Replication

Analysis script:

```text
R/blog_post11_analysis.R
```

Quarto source:

```text
blog/posts/post11/
```

---

## Reproducibility

The main goal of the repository is to keep the published results connected to the code that generated them.

Whenever possible:

- data are obtained or processed programmatically,
- raw data are kept separate from derived data,
- transformations are documented in R or Python scripts,
- sampling weights are used when required,
- figures are generated directly from the analysis,
- and output files are saved rather than manually copied into the website.

Some external datasets are not stored in the repository because of licensing, redistribution restrictions, or file-size limits. In those cases, the relevant blog-post section explains how to obtain the data.

## Website

The rendered website is stored in:

```text
docs/
```

and published through GitHub Pages.
