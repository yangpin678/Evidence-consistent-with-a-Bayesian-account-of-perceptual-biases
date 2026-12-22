# Data and Analysis Code for the Slant Perception Study

## 1. Overview

This repository contains experimental data, processed datasets, MATLAB analysis scripts, and supplementary materials associated with our study of three-dimensional slant perception and Bayesian cue integration.

The study comprises two experiments, each involving two psychophysical tasks:

- **Slant discrimination:** measurement of sensitivity to differences in surface slant, estimation of discrimination thresholds, and assessment of cue weights.
- **Slant estimation:** measurement of perceived surface slant and calculation of perceptual gains.

The study examines slant perception under different viewing distances and depth-cue conditions, including texture-only, stereo-only, and combined-cue conditions.

## 2. Repository structure

```text
Repository/
├── Experiment1/
├── Experiment2/
├── PAL.zip
├── README.md
├── fig S1 weights .eps
├── fig S2 pred estimates.eps
├── supplementary.docx
└── supplementary.pdf
```

Each experiment contains original participant-level records, manually organized processed datasets, and MATLAB analysis scripts. The following schematic uses X = 1 or 2 for the corresponding experiment.

```text
ExperimentX/
├── [Participant-specific folders]/
├── discriminationData_expX/
│   ├── discrimination_thresholds.csv
│   ├── observed_cue_weights.csv
│   ├── predicted_cue_weights.csv
│   └── [MATLAB statistical analysis scripts]
├── estimatesData_expX/
│   ├── estimated_slant_[cue]_[distance].csv
│   ├── perceptual_gain_[cue]_[distance].csv
│   └── [MATLAB statistical analysis scripts]
├── data_hlm_probit.mat
├── data_hlm_probit.csv
├── discrimination_analysis.m
├── estimate_data_analysis.m
├── modelFit.m
├── sigma_gain_probit.csv
└── sigmaTest.m
```

## 3. Description of files

### Experimental data

| File or folder | Description |
|---|---|
| Participant-specific folders | Original participant-level experimental records. Folder identifiers distinguish participants. |
| `data_hlm_probit.mat` | MATLAB dataset associated with the probit-based discrimination analysis. |
| `discriminationData_expX/` | Processed discrimination thresholds and cue weights in CSV format, with statistical analysis scripts. |
| `estimatesData_expX/` | Processed slant estimates and perceptual gains in CSV format, with statistical analysis scripts. |
| `data_hlm_probit.csv` | CSV counterpart of the MATLAB modeling table. |

The manually organized datasets are provided alongside the original experimental records and analysis scripts. They are not substitutes for the original trial-level observations. The raw-data processing scripts and the processed datasets are provided separately so that readers can inspect the original observations and reproduce statistical analyses directly from the processed data.

### Processed CSV datasets

Each processed CSV file contains one row per participant, identified by `participant_id`.

**Discrimination data** (`discriminationData_expX/`):

| File | Variables and units |
|---|---|
| `discrimination_thresholds.csv` | `threshold_[cue]_[distance]cm_[slant]deg`: discrimination thresholds in degrees for 12 conditions (three cues × two distances × two reference slants). |
| `observed_cue_weights.csv` | `observed_cue_weight_[distance]cm_[slant]deg`: empirical cue weights for four distance–slant combinations (dimensionless). |
| `predicted_cue_weights.csv` | `predicted_cue_weight_[distance]cm_[slant]deg`: model-predicted cue weights for the same four combinations (dimensionless). |

Here, `cue` is `texture`, `stereo`, or `combined`; `distance` is 90 or 180 cm; and `slant` is 30 or 60 degrees. Negative empirical weights are retained as stored in the source datasets.

**Estimation data** (`estimatesData_expX/`):

| Filename pattern | Variables and units |
|---|---|
| `estimated_slant_[cue]_[distance].csv` | `estimated_slant_0_deg` through `estimated_slant_70_deg`, in 10-degree increments; estimated slant in degrees. |
| `perceptual_gain_[cue]_[distance].csv` | `perceptual_gain_10_deg` through `perceptual_gain_70_deg`, in 10-degree increments; dimensionless gain, with angular labels retained from the source worksheets. |

Each filename pattern corresponds to six files (three cue conditions × two viewing distances). The estimated slant and gain blocks from each original worksheet are stored separately. The CSV conversion retains the numerical values rather than recalculating them.

### Analysis scripts

| Script | Purpose |
|---|---|
| `discrimination_analysis.m` | Analyzes discrimination-task data, calculates discrimination thresholds and cue weights, and generates the corresponding manuscript plots. |
| `estimate_data_analysis.m` | Analyzes estimation-task data, calculates estimated slant and perceptual gain, and generates the corresponding manuscript plots. |
| `modelFit.m` | Performs Bayesian model fitting. |
| `sigmaTest.m` | Performs analyses related to the prior-width parameter of the Bayesian model. |

### Supplementary materials

| File | Description |
|---|---|
| `PAL.zip` | Archived Palamedes (PAL) package. |
| `fig S1 weights .eps` | Supplementary Figure S1, concerning cue weights. |
| `fig S2 pred estimates.eps` | Supplementary Figure S2, concerning predicted slant estimates. |
| `supplementary.docx` | Supplementary material in editable Word format. |
| `supplementary.pdf` | Supplementary material in PDF format. |

## 4. Software requirements

- MATLAB R2025a.
- Statistics and Machine Learning Toolbox: required for probit regression (`fitglme`), mixed-effects modeling (`fitlme`), repeated-measures ANOVAs (`fitrm`, `ranova`), and t-tests (`ttest`).
- Palamedes Toolbox (PAL), supplied as `PAL.zip` in the repository root.

Extract `PAL.zip` and add the extracted toolbox directory and its subdirectories to the MATLAB search path before running the analyses:

```matlab
addpath(genpath('path_to_extracted_PAL_folder'));
```

Replace the example path with the actual toolbox location. See https://www.palamedestoolbox.org/ for toolbox information.
  
## 5. Running the analyses

Download or clone the complete repository and preserve its directory structure. Open MATLAB and set the current working directory to the relevant experiment folder.

### Experiment 1

Run the following commands from the repository root:

```matlab
cd('Experiment1');
run('discrimination_analysis.m');
run('estimate_data_analysis.m');
```

### Experiment 2

Return to the repository root, then run:

```matlab
cd('Experiment2');
run('discrimination_analysis.m');
run('estimate_data_analysis.m');
```

The discrimination analysis generates plots of discrimination thresholds and cue weights. The estimation analysis generates plots of estimated slant and perceptual gain. Repeat the analyses independently for each experiment.

### Statistical analyses of processed data

For each experiment, set the MATLAB current working directory to `discriminationData_expX/` and run the statistical analysis `.m` files supplied there. These scripts use the accompanying CSV datasets to perform ANOVAs and paired-samples t-tests, including Holm-adjusted tests of the viewing-distance effect for each cue–slant combination.

Next, set the working directory to `estimatesData_expX/` and run the statistical analysis `.m` files supplied there. These scripts perform repeated-measures ANOVAs of estimated slant and perceptual gain, orthogonal polynomial contrasts of estimated slant, and linear and quadratic slant-trend × viewing-distance interaction tests separately for each cue condition.

The polynomial tests use participant-level orthogonal contrast scores; the interaction tests compare those scores between the two viewing distances. The equivalent one-degree-of-freedom F statistic is the squared t statistic. The distance-effect t-tests use Holm adjustment across six comparisons within each experiment. The ordinary 95% confidence intervals are not multiplicity-adjusted.

Run each experiment independently. The processed-data analyses can be run without repeating the raw-data processing steps.

### Bayesian modeling

Return to the main experiment directory and run `sigmaTest.m` and `modelFit.m`. These scripts can be executed independently using the supplied MATLAB modeling table. 

### `sigmaTest.m` — Optimization of the Bayesian prior width

This script evaluates the goodness of fit of the Bayesian model across different values of the prior standard deviation ($\sigma_0$) and identifies the optimal prior width for predicting perceptual gain.

**Required input file**

- `data_hlm_probit.mat`: A MATLAB data file containing a table named `tbl`, which includes the following variables:

| Variable | Description | Unit |
|---|---|---|
| `sub` | Participant identifier | Categorical identifier |
| `threshold` | Discrimination threshold estimated from the discrimination task | Degrees |
| `percept_gain` | Observed perceptual gain derived from the slant estimation task | Dimensionless |
| `gain_pre` | Bayesian-predicted perceptual gain, generated or overwritten during script execution | Dimensionless |

**Execution instructions**

1. Set the MATLAB current working directory to the corresponding experiment folder (`Experiment1` or `Experiment2`).
2. Ensure that `data_hlm_probit.mat` is located in the same directory as `sigmaTest.m`.
3. Run `sigmaTest.m`.

The script can be executed independently of the other analysis scripts because the required discrimination thresholds and perceptual gains are provided in `data_hlm_probit.mat`.

**Analysis procedure**

The script performs a grid search over 100 candidate values of the prior standard deviation, ranging from 1° to 50°. For each candidate value, Bayesian-predicted perceptual gains are calculated using the discrimination thresholds. A linear mixed-effects model is then fitted to examine the relationship between predicted and observed perceptual gains, with participant-specific random intercepts.

Model performance is evaluated using the Akaike Information Criterion (AIC), Bayesian Information Criterion (BIC), and log-likelihood. The optimal prior standard deviation is identified according to each criterion. An AIC-based support interval is calculated using candidate values satisfying ΔAIC ≤ 2.

The final linear mixed-effects model is fitted using the optimal prior standard deviation identified by AIC.

**Outputs**

The script produces the following numerical outputs in the MATLAB Command Window:

- Optimal prior standard deviation based on AIC.
- Optimal prior standard deviation based on BIC.
- Optimal prior standard deviation based on log-likelihood.
- AIC-based support interval for the prior standard deviation.
- Summary of the final linear mixed-effects model.

The script also generates two figures:

1. AIC as a function of the candidate prior standard deviation, with a vertical dashed line indicating the optimal value.
2. A scatter plot of observed perceptual gains against Bayesian-predicted perceptual gains obtained using the optimal prior standard deviation, with a dashed identity line.

### `modelFit.m` — Bayesian model fitting and statistical model comparisons

This script evaluates the ability of the Bayesian model to predict observed perceptual gains from discrimination thresholds. It also performs a series of linear mixed-effects model comparisons to assess the explanatory power of the Bayesian predictions and individual differences in the relationship between predicted and observed perceptual gains.

**Required input file**

`data_hlm_probit.mat`: A MATLAB data file containing a table named `tbl` with the following variables:

| Variable | Description |
|---|---|
| `sub` | Participant identifier |
| `dist` | Viewing distance condition |
| `slant` | Simulated slant condition |
| `stereo` | Binocular disparity cue condition |
| `texture` | Texture cue condition |
| `threshold` | Discrimination threshold obtained from the discrimination task |
| `percept_gain` | Observed perceptual gain obtained from the slant estimation task |
| `gain_pre` | Bayesian-predicted perceptual gain, calculated during script execution |

**Analysis procedure**

The script performs the following analyses:

1. **Bayesian prediction of perceptual gain.** Predicted perceptual gains are calculated from the discrimination thresholds using the Bayesian model, with the prior standard deviation fixed at 20°. This parameter can be modified to examine predictions under different prior widths.

2. **Comparison of predicted and observed perceptual gains.** A scatter plot is generated to visualize the relationship between Bayesian-predicted and empirically observed perceptual gains, with an identity line indicating perfect agreement.

3. **Comparison of alternative statistical models.** Linear mixed-effects models with participant-specific random intercepts are fitted to evaluate:
   - Whether discrimination thresholds explain additional variance in observed perceptual gains beyond the experimental factors (viewing distance, simulated slant, stereo information, and texture information).
   - Whether the experimental factors explain additional variance in observed perceptual gains beyond that accounted for by the Bayesian-predicted perceptual gains.

4. **Assessment of individual differences.** Two linear mixed-effects models are compared: one containing participant-specific random intercepts and another containing both participant-specific random intercepts and random slopes for Bayesian-predicted perceptual gain. This comparison assesses whether allowing the relationship between predicted and observed perceptual gains to vary across participants improves model fit.

**Outputs**

The script generates:

- A scatter plot of Bayesian-predicted versus observed perceptual gains.
- Linear mixed-effects model summaries.
- Likelihood-ratio tests for nested model comparisons.
- Model fit statistics, including AIC, BIC, log-likelihood, and deviance.
- Chi-square statistics and associated p-values for the comparison between the random-intercept and random-slope models.

**Execution instructions**

1. Set the MATLAB current working directory to the corresponding experiment folder (`Experiment1` or `Experiment2`).
2. Ensure that `data_hlm_probit.mat` is located in the same directory as `modelFit.m`.
3. Run `modelFit.m`.

The script can be executed independently of the other analysis scripts because the required discrimination thresholds and observed perceptual gains are provided in `data_hlm_probit.mat`.

**Software requirements and dependencies**

Both modeling scripts require MATLAB and the Statistics and Machine Learning Toolbox. Their external data input is `data_hlm_probit.mat`; the CSV counterpart is provided for access in other software. Neither script requires `sigma_gain_probit.xlsx`.

## 6. Data dictionary

The following variables occur in the discrimination analysis code. The table below describes the variables used in the discrimination and modeling scripts. Coding that has not been confirmed is explicitly identified.

| Variable | Description | Units or coding |
|---|---|---|
| `sub` | Participant identifier | Anonymized identifier |
| `slant` | Reference surface slant in the discrimination analysis | Degrees; 30 and 60 in the supplied analysis code |
| `tex` | Texture condition in binocular trials | 1 = informative texture; 2 = stereo-only condition, as selected by the supplied analysis code |
| `slant_delta` | Slant-difference predictor | Degrees; ±5° as documented in the original README |
| `dist_delta` | Distance-difference predictor | 
| `perturb` | Cue perturbation predictor | 0 = unperturbed; nonzero coding to be confirmed |
| `resp` | Binary discrimination response | 0 = incorrect, 1 = correct (original README coding; verify against response definition) |
| `dist` | Viewing-distance condition | 0 = short, 90cm; 1 = long 180cm in the supplied analysis loop; verify coding in archived datasets |
| `stereo` | Stereo condition indicator, where present | 1 = present (verify remaining codes) |
| `texture` | Texture condition indicator, where present | 1 = present (verify remaining codes) |

Derived quantities include discrimination thresholds (degrees, if the slant predictor is expressed in degrees), cue weights (dimensionless), estimated slant (degrees), and perceptual gain (dimensionless).



## 7. Reproducing manuscript results

| Result | Relevant script |
|---|---|
| Discrimination thresholds | `discrimination_analysis.m` |
| Empirical cue weights | `discrimination_analysis.m` |
| Estimated slant | `estimate_data_analysis.m` |
| Perceptual gain | `estimate_data_analysis.m` |
| Bayesian model fitting | `modelFit.m` |
| Prior-width analysis | `sigmaTest.m` |

Figures 1 and 2 are illustrative. 

discrimination_analysis.m : produces figure 3 and figure S1 (cue weight from discrimination task).

estimate_data_analysis.m: produces figure 4, figure 5 and figure S1(cue weight from estimate task).

sigmaTest.m: produces figure 6 and figure S2.

## 8. Data formats

Original participant-level experimental records are provided alongside processed datasets. The processed discrimination and estimation datasets and the Bayesian modeling table are available in non-proprietary, machine-readable CSV format with descriptive variable names. The original MATLAB modeling file is retained for compatibility with the analysis scripts. The MATLAB scripts provide procedures for raw-data processing, statistical analyses, and figure generation.

## 9. Citation

If you use the data, code, or other materials provided in this repository,
please cite the original research article.

### Research Article

Yang, P., Saunders, J., Sun, E., & Chen, Z. (in press).
Evidence consistent with a Bayesian account of perceptual biases:
cue reliabilities influence mapping between actual and perceived 3D slant.
*Proceedings of the Royal Society B: Biological Sciences*.
https://doi.org/10.1098/rspb.2026.2871

## 10. License


The data and analysis code provided in this repository are licensed under the [Creative Commons Attribution 4.0 International (CC BY 4.0) Licence](https://creativecommons.org/licenses/by/4.0/), consistent with the licence specified in the corresponding Zenodo record.

Users are free to share, reproduce, adapt, and redistribute the data and code for any purpose, including commercial use, provided that appropriate credit is given, a link to the licence is provided, and any modifications are indicated.

Third-party software and packages remain subject to their respective licences.

## 11. Contact

For questions regarding the data or analysis procedures, please contact the corresponding author. 
