
from pathlib import Path
import numpy as np
import pandas as pd
import matplotlib.pyplot as plt

ROOT = Path(__file__).resolve().parents[1]
IMAGE_DIR = ROOT / "images"
DATA_DIR = ROOT / "data" / "derived"

IMAGE_DIR.mkdir(parents=True, exist_ok=True)
DATA_DIR.mkdir(parents=True, exist_ok=True)

rng = np.random.default_rng(2026)

true_mean = 40
true_sd = 8
n = 150
n_boot = 1000
n_sim = 1000
n_null = 20000


# Bootstrap confidence interval

sample = rng.normal(true_mean, true_sd, n)
sample_mean = sample.mean()

boot_samples = rng.choice(sample, size=(n_boot, n), replace=True)
boot_means = boot_samples.mean(axis=1)

ci_low, ci_high = np.percentile(boot_means, [2.5, 97.5])

print(f"Sample mean: {sample_mean:.3f}")
print(f"95% bootstrap CI: [{ci_low:.3f}, {ci_high:.3f}]")

pd.DataFrame({
    "bootstrap_mean": boot_means
}).to_csv(DATA_DIR / "blog8_bootstrap_means.csv", index=False)

fig, ax = plt.subplots(figsize=(9, 5.5))

ax.hist(
    boot_means,
    bins=35,
    color="#6F9FB5",
    edgecolor="white",
    alpha=0.9
)

ax.axvline(
    ci_low, color="#D66B50", linestyle="--",
    linewidth=2, label="95% bootstrap CI"
)
ax.axvline(
    ci_high, color="#D66B50", linestyle="--", linewidth=2
)
ax.axvline(
    true_mean, color="#277D69", linewidth=2,
    label="True population mean = 40"
)

ax.set_title("Bootstrap Distribution of the Sample Mean")
ax.set_xlabel("Mean weekly working hours")
ax.set_ylabel("Number of bootstrap samples")
ax.legend(frameon=False)

fig.tight_layout()
fig.savefig(
    IMAGE_DIR / "blog8_bootstrap_distribution.png",
    dpi=200, bbox_inches="tight"
)
plt.close(fig)


# Confidence interval coverage

results = []

for i in range(n_sim):
    s = rng.normal(true_mean, true_sd, n)
    resamples = rng.choice(s, size=(n_boot, n), replace=True)
    means = resamples.mean(axis=1)

    low, high = np.percentile(means, [2.5, 97.5])

    results.append({
        "experiment": i + 1,
        "sample_mean": s.mean(),
        "ci_lower": low,
        "ci_upper": high,
        "covered": low <= true_mean <= high
    })

coverage = pd.DataFrame(results)
coverage_rate = coverage["covered"].mean()

print(f"\nCoverage rate: {coverage_rate:.2%}")
print(f"Missed intervals: {(~coverage['covered']).sum()}")

coverage.to_csv(
    DATA_DIR / "blog8_coverage_intervals.csv",
    index=False
)

fig, ax = plt.subplots(figsize=(9, 8))

for _, row in coverage.head(80).iterrows():
    color = "#298774" if row["covered"] else "#D65B57"

    ax.plot(
        [row["ci_lower"], row["ci_upper"]],
        [row["experiment"], row["experiment"]],
        color=color, linewidth=2
    )
    ax.scatter(
        row["sample_mean"], row["experiment"],
        color=color, s=12
    )

ax.axvline(
    true_mean, color="black", linestyle="--",
    linewidth=2, label="True mean = 40"
)

ax.set_title(
    f"Do 95% Confidence Intervals Cover the Truth?\n"
    f"Coverage across {n_sim} experiments: {coverage_rate:.1%}"
)
ax.set_xlabel("Mean weekly working hours")
ax.set_ylabel("Experiment number (first 80)")
ax.invert_yaxis()
ax.legend(frameon=False)

fig.text(
    0.5, 0.01,
    "Green intervals contain the true mean; red intervals miss it.",
    ha="center", fontsize=10
)

fig.tight_layout(rect=[0, 0.04, 1, 1])
fig.savefig(
    IMAGE_DIR / "blog8_confidence_interval_coverage.png",
    dpi=200, bbox_inches="tight"
)
plt.close(fig)


# Hypothesis test: H0 is that the mean equals 40

se = true_sd / np.sqrt(n)

null_samples = rng.normal(true_mean, true_sd, size=(n_null, n))
null_means = null_samples.mean(axis=1)
null_z = (null_means - true_mean) / se

test_sample = rng.normal(41.2, true_sd, n)
observed_mean = test_sample.mean()
observed_z = (observed_mean - true_mean) / se

p_value = (
    np.sum(np.abs(null_z) >= abs(observed_z)) + 1
) / (n_null + 1)

critical = 1.96
reject = abs(observed_z) > critical
rejection_rate = np.mean(np.abs(null_z) > critical)

print(f"\nObserved sample mean: {observed_mean:.3f}")
print(f"Observed z-statistic: {observed_z:.3f}")
print(f"Simulated p-value: {p_value:.4f}")
print(f"Reject H0 at 5%: {reject}")
print(f"Rejection rate under H0: {rejection_rate:.2%}")

fig, ax = plt.subplots(figsize=(9, 5.5))

ax.hist(
    null_z,
    bins=65,
    density=True,
    color="#799AB4",
    edgecolor="white",
    alpha=0.85,
    label="Simulated null distribution"
)

ax.axvspan(
    -4.5, -critical, color="#E69A6C",
    alpha=0.20, label="5% rejection regions"
)
ax.axvspan(
    critical, 4.5, color="#E69A6C", alpha=0.20
)

ax.axvspan(
    -4.5, -abs(observed_z), color="#D64D56",
    alpha=0.40, label="Outcomes counted in p-value"
)
ax.axvspan(
    abs(observed_z), 4.5, color="#D64D56", alpha=0.40
)

ax.axvline(
    -critical, color="#C36C36", linestyle="--"
)
ax.axvline(
    critical, color="#C36C36", linestyle="--"
)
ax.axvline(
    observed_z, color="black", linewidth=2,
    label=f"Observed z = {observed_z:.2f}"
)

ax.set_xlim(-4.5, 4.5)
ax.set_title("Hypothesis Testing Under the Null Hypothesis")
ax.set_xlabel("Z-statistic")
ax.set_ylabel("Density")
ax.legend(frameon=False, fontsize=9)

fig.tight_layout()
fig.savefig(
    IMAGE_DIR / "blog8_null_hypothesis_test.png",
    dpi=200, bbox_inches="tight"
)
plt.close(fig)


# Save results

summary = pd.DataFrame([
    {"measure": "true_mean", "value": true_mean},
    {"measure": "sample_size", "value": n},
    {"measure": "bootstrap_repetitions", "value": n_boot},
    {"measure": "coverage_experiments", "value": n_sim},
    {"measure": "sample_mean", "value": sample_mean},
    {"measure": "bootstrap_ci_lower", "value": ci_low},
    {"measure": "bootstrap_ci_upper", "value": ci_high},
    {"measure": "coverage_rate", "value": coverage_rate},
    {"measure": "observed_test_mean", "value": observed_mean},
    {"measure": "observed_z", "value": observed_z},
    {"measure": "simulated_p_value", "value": p_value},
    {"measure": "null_rejection_rate", "value": rejection_rate}
])

summary.to_csv(
    DATA_DIR / "blog8_simulation_summary.csv",
    index=False
)

print("\nSimulation summary:")
print(summary.to_string(index=False))

print("\nFigures:", IMAGE_DIR.resolve())
print("Data:", DATA_DIR.resolve())
