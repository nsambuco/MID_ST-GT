# Reproducible Human Reward Imaging Phenotypes Exhibit Differential Sensitivity to Dopamine D2 Receptor Antagonism

Data and code accompanying:

> Sambuco, N., Lupo, A., Hawkins, P. C. T., Selvaggi, P., Antonucci, L. A., Bertolino, A., Blasi, G., Di Palo, P., Grassi, L., Grasso, D., Homan, P., Leggio, G. M., Massari, F., Monteleone, A. M., Osugo, M., Passiatore, R., Raio, A., Rampino, A., Banaschewski, T., Barker, G. J., Bokde, A. L. W., Brühl, R., Desrivières, S., Flor, H., Garavan, H., Gowland, P., Grigis, A., Heinz, A., Martinot, J. L., Martinot, M. L. P., Artiges, E., Nees, F., Orfanos, D. P., Poustka, L., Smolka, M. N., Holz, N., Vaidya, N., Walter, H., Whelan, R., Schumann, G., Apulian Network on Risk for Psychosis, Howes, O. D., Mehta, M. A., & Pergola, G.
> *fMRI Reward Response Classifies Human Participants into Sign- and Goal-Trackers and Is Associated with Response to Antipsychotics.*

Contact: nicolasambuco@gmail.com, a.lupo412@gmail.com

## What is here

| Folder | Contents |
|---|---|
| `code/` | R scripts for the three clustering analyses |
| `data/` | Region-of-interest BOLD values used as clustering input, 200-participant subsets |
| `rois/` | Meta-analytically defined ROI atlases (anticipation and outcome) |
| `group-maps/` | Group-level whole-brain statistical maps per cohort, phase and phenotype |
| `source-data/` | Numerical source data underlying every graph panel of Figures 2, 3 and 4, plus a script that redraws them |

## Quick start

Clone the repository and run the scripts **from the repository root**, so that the
relative paths to `data/` resolve:

```r
setwd("/path/to/MID_ST-GT")
source("code/Hierarchical_Kmeans_DISCOVERY.R")
```

R packages used: `readxl`, `scales`, `datawizard`, `factoextra`, `tidyr`, `dplyr`,
`ggplot2`, `ggpubr`, `caret`, `clue`.

```r
install.packages(c("readxl","scales","datawizard","factoextra","tidyr",
                   "dplyr","ggplot2","ggpubr","caret","clue"))
```

## `code/`

Run in this order. Each script is self-contained and re-reads its input.

1. **`Hierarchical_Kmeans_DISCOVERY.R`** (Analysis 1)
   Hierarchical k-means clustering (k = 3) of the Discovery cohort. Input is
   `data/dataset_clustering.xlsx`. BOLD values are rescaled to the interval
   [-1, 1], site is regressed out with `datawizard::adjust()`, and clusters are
   labelled ST, INT and GT on the basis of their mean ROI profile.

2. **`Leave_Site_Out_Validation_DISCOVERY.R`** (Analysis 2)
   Leave-site-out validation within the Discovery cohort. The k = 3 solution is
   fitted on all sites but one, the ST and GT centroids are projected onto the
   held-out site, and agreement with a within-site k = 2 solution is quantified
   (sensitivity, specificity, balanced accuracy, Cohen's kappa). The variable
   `test_site` near the top of the script selects the held-out site; re-run the
   script once per site.

3. **`Hierarchical_Kmeans_EXTERNAL_DATASETS.R`** (Analysis 3)
   Generalisation to the Replication cohort. The Discovery ST and GT centroids
   are projected onto `data/External_dataset.xlsx`, and the resulting assignment
   is compared against an independent k = 2 solution fitted directly on the
   Replication data.

## `data/`

Both files hold mean BOLD contrast values in the 22 meta-analytic ROIs, one row
per participant.

> **These are 200-participant subsets of the cohorts, not the full samples.**
> They are provided so that the clustering scripts can be run end to end
> without access to the complete datasets. Running the scripts on them
> exercises every step of the analysis, but the resulting cluster solution is
> not the one reported in the paper, which was fitted on the full cohorts.

| File | Columns | Notes |
|---|---|---|
| `dataset_clustering.xlsx` | `code`, `site`, `sex`, `sex_M0F1`, then 12 `ANT_*` and 10 `OUT_*` ROI columns | Discovery cohort subset. Multi-site, so `site` serves both as an adjustment covariate and as the leave-site-out grouping. |
| `External_dataset.xlsx` | `code`, `sex`, `sex_M0F1`, then the same 22 ROI columns | Replication cohort subset. Single site, so no `site` column. |

ROI column names follow the `PHASE_index.Region` convention and correspond
one-to-one with the atlas labels listed below.

`code` is an arbitrary within-file identifier. See the paper's data
availability statement regarding the full cohorts.

## `rois/`

Meta-analytically derived ROIs used to extract BOLD signal, taken from a
published meta-analysis of the Monetary Incentive Delay task that did not
include any of the datasets analysed here. Separating anticipation from outcome
allows cue-driven and outcome-driven responses to be examined separately.

Both files are integer label atlases at 2 mm isotropic resolution on a
77 x 96 x 79 grid.

**`winA_Clust.nii.gz`, anticipation, 12 ROIs**

| Label | Region | | Label | Region |
|---|---|---|---|---|
| 1 | VStr.R | | 7 | AntInsula.L |
| 2 | VStr.L | | 8 | LatOccipital.R |
| 3 | Thal | | 9 | Motor.R |
| 4 | SMA | | 10 | LatOccipital.L |
| 5 | Motor.L | | 11 | MFG.R |
| 6 | AntInsula.R | | 12 | MFG.L |

**`winO_Clust.nii.gz`, outcome, 10 ROIs**

| Label | Region | | Label | Region |
|---|---|---|---|---|
| 1 | vmPFC | | 6 | SPL.R |
| 2 | VStr.L | | 7 | LatOccipital.L |
| 3 | VStr.R | | 8 | IFG.R |
| 4 | PCC | | 9 | MFG.L |
| 5 | LatOccipital.R | | 10 | SPL.L |

## `group-maps/`

Group-level SPM t maps, 2 mm isotropic, one file per combination of cohort
(Discovery, Replication), task phase (ANT = anticipation, OUT = outcome) and
phenotype (ST = sign-trackers, GT = goal-trackers).

Naming: `{Cohort}_{Phase}_{Phenotype}_wholebrain.nii.gz`

The maps are positive-tail thresholded. Voxels below threshold, and voxels
outside the analysis mask, are stored as `NaN` rather than zero, so masking
by `isnan` recovers the suprathreshold set. The threshold was applied
per contrast, so the surviving extent and the lowest surviving t differ
between files. Those values are listed here so that anyone reusing a map
knows what it contains before opening it.

| Cohort | Phase | Phenotype | Voxels above threshold | Lowest t | Highest t |
|---|---|---|---:|---:|---:|
| Discovery | ANT | ST | 210,918 | 0.97 | 32.40 |
| Discovery | ANT | GT | 4,916 | 2.57 | 8.28 |
| Discovery | OUT | ST | 2,550 | 2.80 | 16.94 |
| Discovery | OUT | GT | 130,405 | 1.24 | 11.28 |
| Replication | ANT | ST | 174,629 | 1.17 | 16.65 |
| Replication | ANT | GT | 160 | 4.09 | 6.81 |
| Replication | OUT | ST | 60,295 | 1.43 | 10.97 |
| Replication | OUT | GT | 186,608 | 1.16 | 19.41 |

Negative-tail effects are not included in these files. The embedded SPM
header string reads `SPM{T}-filtered: u = -Inf, k = 0`; it is a leftover from
the export step and does not describe the thresholding actually applied.
Please rely on the table above.

Note that the ROI atlases in `rois/` sit on a different bounding box from
these maps (77 x 96 x 79 against 97 x 115 x 97, both 2 mm). Reslice one onto
the other before combining them.

## `source-data/`

Numerical values behind every graph panel of Figures 2, 3 and 4, in the format
requested by Nature Communications.

| File | Contents |
|---|---|
| `Source_Data.xlsx` | One sheet per panel, twelve panel sheets plus a `README` sheet |
| `Source_Data_figures.R` | Redraws all seventeen sub-panels from the workbook |
| `README.md` | Sheet index, column definitions and de-identification statement |

```
cd source-data
Rscript Source_Data_figures.R Source_Data.xlsx
```

Panels are written to `source-data/Source_Data_figures/` as one PDF each. This
script needs only `readxl`, `ggplot2`, `dplyr` and `tidyr`. See
[`source-data/README.md`](source-data/README.md) for the full description of
each sheet.

The workbook carries no participant identifiers, age, sex, acquisition site or
scan date, and rows are randomly ordered within each sheet.

## Notes on file formats

NIfTI images are distributed gzip-compressed (`.nii.gz`), which every standard
neuroimaging tool reads directly (FSL, AFNI, SPM, MRIcron, nilearn). No manual
extraction step is needed.

## License

Released under CC BY 4.0. See [LICENSE](LICENSE). If you use these materials,
please cite the paper above.
