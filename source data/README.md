# Source Data

Data underlying the graph panels of Figures 2, 3 and 4 and of the Supplementary Figures
whose underlying data are included, together with the code that regenerates them.

## Contents

| File | Description |
|---|---|
| `Source_Data.xlsx` | One sheet per graph panel. Each sheet holds the values plotted in that panel. |
| `Source_Data_figures.R` | Reads the workbook and regenerates every panel. |
| `README.md` | This file. |

## Reproducing the panels

```
Rscript Source_Data_figures.R Source_Data.xlsx
```

Panels are written to `./Source_Data_figures/` as PDF, one file per panel
(twenty-three files, since several figures comprise more than one sub-panel).

Requires R with `readxl`, `ggplot2`, `dplyr` and `tidyr`. No other packages are needed.
Tested on R 4.3.3.

## Sheet index

| Sheet | Panel | Plotted values | Rows |
|---|---|---|---|
| `Figure 2a` | Discovery cohort, pattern of brain activity | Standardized BOLD per region and phase | 19,580 |
| `Figure 2c` | Replication cohort, pattern of brain activity | Standardized BOLD per region and phase | 5,390 |
| `Figure 2e` | Cognitive and personality profiling | Wilcoxon rank-sum results per measure and cluster | 88 |
| `Figure 3a` | Pharmacological cohorts, pattern of brain activity | Standardized BOLD per region and phase, placebo session | 1,540 |
| `Figure 3b` | Placebo versus drug, anticipation | Ventral striatal response by condition | 144 |
| `Figure 3c` | Placebo versus drug, outcome | Ventral striatal response by condition | 144 |
| `Figure 4a` | Clinical cohort, pattern of brain activity | Standardized BOLD per region and phase | 572 |
| `Figure 4c` | Ventral striatal BOLD, patients and controls | Anticipation BOLD by group and cluster | 228 |
| `Figure 4d` | D2 affinity and ventral striatal BOLD | Residualized values | 24 |
| `Figure 4e` | Negative symptoms and ventral striatal BOLD | Residualized values | 25 |
| `Figure 4f` | Negative symptoms by cluster | PANSS Negative Scale total | 25 |
| `Figure 4g` | D2 affinity and negative symptoms | Residualized values | 24 |
| `Supplementary Fig 3a` | GMM model selection | BIC of Gaussian mixture models with one to five components, fitted to PC1 | 5 |
| `Supplementary Fig 3b` | Gaussian decomposition of PC1 | Participant scores on the first principal component, with the k = 2 label | 890 |
| `Supplementary Fig 3c` | Multivariate distance permutation test | Mahalanobis distance, observed and under 1,000 label permutations | 1,001 |
| `Supplementary Fig 5` | Leave-site-out validation | Classification performance in each held-out acquisition site | 8 |
| `Supplementary Fig 6` | Profiling across clustering methods | Wilcoxon rank-sum results per measure and cluster, under two labelings | 176 |
| `Supplementary Fig 8` | Trial-by-trial ventral striatal response | Ventral striatal beta estimate per trial | 11,312 |

The workbook also contains a `README` sheet repeating the definitions below.

## Column definitions

**Bar-panel sheets** (`Figure 2a`, `Figure 2c`, `Figure 3a`, `Figure 4a`)

| Column | Description |
|---|---|
| `cohort` | Cohort, where a sheet combines more than one (`Figure 3a` only). |
| `drug_arm` | Pharmacological agent administered (`Figure 3a` only). Values are placebo-session measurements in all cases. |
| `cluster` | Imaging phenotype. |
| `phase` | `Anticipation` or `Outcome`. |
| `roi` | Region of interest. |
| `bold_signal` | Standardized BOLD contrast estimate for that participant and region. |

Bars are the group mean of `bold_signal` within each cluster, region and phase; error bars are
the 95% confidence interval of the mean, computed as 1.96 x SEM; overlaid points are the
individual values.

**`Figure 2e`**

| Column | Description |
|---|---|
| `cohort`, `domain`, `instrument`, `task`, `measure` | Identify the neuropsychological measure. |
| `cluster` | Imaging phenotype the row summarises. |
| `n` | Number of participants contributing to that cluster and measure. |
| `mean_scaled`, `sd_scaled` | Mean and standard deviation of the standardized score. |
| `wilcoxon_W`, `Z`, `p_uncorrected`, `p_FDR` | Wilcoxon rank-sum test results. |
| `effect_size_r` | Effect size r, unsigned. |
| `direction` | `ST>GT` or `GT>ST`, giving the sign of the plotted point. |

The plotted point is `effect_size_r` signed by `direction`; the error bar is plus or minus
`sqrt((1 - r^2) / (N_total - 2))`, where `N_total` is the sum of `n` across the two clusters
of that measure; an asterisk marks `p_FDR < 0.05`.

**`Figure 3b`, `Figure 3c`**

| Column | Description |
|---|---|
| `drug_panel` | Sub-panel: `Haloperidol/Risperidone`, `Amisulpride` or `Aripiprazole`. |
| `drug_arm` | Agent administered to that participant. |
| `participant` | Arbitrary within-sheet code linking a participant's placebo and drug measurements. |
| `cluster` | Imaging phenotype. |
| `condition` | `Placebo` or `Drug`. |
| `value` | Ventral striatal response. |
| `value_type` | Scaling of `value`; see below. |

Grey lines join the two `condition` values sharing a `participant` code; coloured lines join
the cluster means. Single-dose values are raw BOLD change. Repeated-dose values are
z-scored within phase across the repeated-dose sample, so that anticipation and outcome are on
a common scale; the `value_type` column records which applies to each row.

**`Figure 4c`**

| Column | Description |
|---|---|
| `group` | `Neurotypical controls` or `Patients`. |
| `diagnosis` | `Patient` or `Control`. |
| `cluster` | Imaging phenotype. |
| `vStr_anticipation_bold` | Standardized BOLD in the ventral striatum during anticipation. |

**`Figure 4d`, `Figure 4e`, `Figure 4g`**

Each sheet holds `cluster` and the two residualized variables plotted on the x and y axes.
Values are residuals after regression on age and sex. The line is the ordinary least-squares
fit and the band its 95% confidence interval.

**`Figure 4f`**

`cluster` and `PANSS_negative_total`, the PANSS Negative Scale total score.

**`Supplementary Fig 3a`**

| Column | Description |
|---|---|
| `n_components` | Number of components of the Gaussian mixture model, 1 to 5. |
| `BIC` | Bayesian Information Criterion of that model, fitted to PC1. Lower values indicate better fit; the minimum identifies the preferred solution. |

**`Supplementary Fig 3b`**

| Column | Description |
|---|---|
| `cluster` | Cluster membership under the two-cluster solution. |
| `PC1` | Participant score on the first principal component. |

Grey bars are the density histogram of `PC1`. The two coloured curves are the normal density of
each cluster weighted by its mixing proportion, and the dashed curve is their sum. Ashman's D is
computed from the two cluster means and standard deviations as
`sqrt(2) * |mu1 - mu2| / sqrt(sd1^2 + sd2^2)`.

**`Supplementary Fig 3c`**

| Column | Description |
|---|---|
| `source` | `Permuted labels` for the 1,000 null values, `Observed` for the single observed value. |
| `mahalanobis_distance` | Mahalanobis distance between the sign-tracker and goal-tracker centroids across all 22 region-of-interest dimensions. |

The histogram is the null distribution obtained by randomly permuting cluster labels 1,000
times and the vertical line is the observed distance.

**`Supplementary Fig 5`**

| Column | Description |
|---|---|
| `site` | Held-out acquisition site (BER, Berlin; DRE, Dresden; DUB, Dublin; HAM, Hamburg; LON, London; MAN, Mannheim; NOT, Nottingham; PAR, Paris). |
| `sensitivity_pct`, `specificity_pct` | Sensitivity and specificity in the held-out site, as percentages. |
| `replicability_pct` | Replicability, the mean of sensitivity and specificity (balanced accuracy). |
| `overall_accuracy_pct` | Overall accuracy in the held-out site. |

The black line plots `overall_accuracy_pct` and the grey line `replicability_pct`; the dashed
lines are the means of each across the eight sites. Each site yields a single estimate, so no
error bars apply.

**`Supplementary Fig 6`**

Columns are those of `Figure 2e`, with one addition:

| Column | Description |
|---|---|
| `analysis` | Labeling of the same participants: `K2`, the k = 2 solution with all participants retained, or `K3drop`, the k = 3 solution with the intermediate group set aside. |

The plotted point and error bar are computed exactly as for `Figure 2e`, with the two
labelings dodged within each measure.

**`Supplementary Fig 8`**

| Column | Description |
|---|---|
| `condition` | `Reward` or `No Reward`. |
| `cluster` | Imaging phenotype. |
| `participant` | Arbitrary within-sheet code identifying the participant contributing the trial. |
| `trial` | Trial number, 1 to 28. |
| `vStr_bold` | Standardized ventral striatal beta estimate for that trial. |

Faint points are the individual trial-level estimates, the line is the linear fit and the band
its 95% confidence interval. The sheet holds the concordant sample of 202 participants
(sign-trackers 58, goal-trackers 144), each contributing 28 trials in each condition.

## Units and processing

BOLD values are reward-versus-control contrast estimates extracted from meta-analytically
defined regions of interest, standardized to the range -1 to 1 and residualized for
acquisition site where applicable, as described in the Methods.

Regions of interest comprise twelve anticipation regions and ten outcome regions:
VStr (ventral striatum), Thal (thalamus), SMA (supplementary motor area), Motor (motor
cortex), AntInsula (anterior insula), LatOccipital (lateral occipital cortex), MFG (middle
frontal gyrus), IFG (inferior frontal gyrus), SPL (superior parietal lobule), PCC (posterior
cingulate cortex) and vmPFC (ventromedial prefrontal cortex). The suffixes `.L` and `.R` denote left and right hemisphere.

Cluster labels are Sign-trackers and Goal-trackers throughout. `Intermediate` appears in the
Discovery cohort only. `Misclassified` appears in the Replication cohort only and denotes
non-concordant cluster assignments.

## De-identification

The workbook contains no participant identifiers, no age, no sex and no scan date. No
participant is linked to an acquisition site; the only site information in the workbook is the
site-level classification performance in `Supplementary Fig 5`, which contains no
participant-level values. Rows are randomly ordered within each sheet and are not linkable across sheets;
`Figure 4d`, `Figure 4e` and `Figure 4g` are ordered independently of one another, so the
variables they contain cannot be recombined into per-participant records.

Sheets in which a participant contributes several values to one panel (`Figure 2a`,
`Figure 2c`, `Figure 3a`, `Figure 4a`) carry no participant key, so individual multivariate
profiles cannot be reconstructed. `Supplementary Fig 3b` holds principal component
scores rather than the underlying region-of-interest values, and likewise carries no
participant key. A within-sheet code is present only in `Figure 3b`,
`Figure 3c` and `Supplementary Fig 8`, where repeated measurements on the same participant
must be linked in order to draw the panel; those codes are assigned from a random permutation
and bear no relation to any study identifier.
