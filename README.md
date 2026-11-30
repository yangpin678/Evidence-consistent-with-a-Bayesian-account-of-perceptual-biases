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

The experiment directories contain participant-level experimental records, manually organized datasets, and MATLAB analysis scripts. The following structure describes the files shown in the experiment directory; the corresponding files and names in each experiment should be checked against its local README.

```text
ExperimentX/
├── [Participant-specific folders]/
├── README.md
├── data_hlm_probit.mat
├── discriminationData.xlsx
├── discrimination_analysis.m
├── estimate_data_analysis.m
├── estimatesData.xlsx
├── modelFit.m
└── sigmaTest.m
```

## 3. Description of files

### Experimental data

| File or folder | Description |
|---|---|
| Participant-specific folders | Original participant-level experimental records. Folder identifiers distinguish participants. |
| `data_hlm_probit.mat` | MATLAB dataset associated with the probit-based discrimination analysis. |
| `discriminationData.xlsx` | Manually organized discrimination-task data for subsequent analyses. |
| `estimatesData.xlsx` | Manually organized estimation-task data for subsequent analyses. |

The manually organized datasets are provided alongside the original experimental records and analysis scripts. They are not substitutes for the original trial-level observations. The experiment-specific README files should document the transformations used to construct these datasets, including aggregation, exclusions, and condition coding.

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
| `PAL.zip` | Archived PAL package. Confirm its version and whether it is required by the analysis scripts. |
| `fig S1 weights .eps` | Supplementary Figure S1, concerning cue weights. |
| `fig S2 pred estimates.eps` | Supplementary Figure S2, concerning predicted slant estimates. |
| `supplementary.docx` | Supplementary material in editable Word format. |
| `supplementary.pdf` | Supplementary material in PDF format. |

## 4. Software requirements

- MATLAB: [R2025a]
- Statistics and Machine Learning Toolbox (required for the probit regression analyses using `fitglme`)
- PAL package
  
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

For the Bayesian modeling and supplementary analyses, the relevant scripts are `modelFit.m` and `sigmaTest.m`. 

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

**Software requirements**

- MATLAB
- Statistics and Machine Learning Toolbox (`fitlme`)

**File dependencies**

The current version of `sigmaTest.m` uses `data_hlm_probit.mat` as its sole external data input. The previously referenced file `sigma_gain_probit.xlsx` is no longer required.

## 6. Data dictionary

The following variables occur in the discrimination analysis code. Definitions and coding should be verified separately for each experiment and dataset.

| Variable | Description | Units or coding |
|---|---|---|
| `sub` | Participant identifier | Anonymized identifier |
| `slant` | Reference surface slant in the discrimination analysis | Degrees; 30 and 60 in the supplied analysis code |
| `tex` | Texture condition in binocular trials | 1 = informative texture; 2 = stereo-only condition, as selected by the supplied analysis code |
| `slant_delta` | Slant-difference predictor | [Confirm units and sign convention] |
| `dist_delta` | Distance-difference predictor | [Confirm definition, units and sign convention] |
| `perturb` | Cue perturbation predictor | 0 = unperturbed; [define other values, units and sign convention] |
| `resp` | Binary discrimination response | [Define 0 and 1] |
| `dist` | Viewing-distance condition | 0 = short; 1 = long in the supplied analysis loop; verify coding in archived datasets |
| `stereo` | Stereo condition indicator, where present | [Define coded values] |
| `texture` | Texture condition indicator, where present | [Define coded values] |

Derived quantities include discrimination thresholds (degrees, if the slant predictor is expressed in degrees), cue weights (dimensionless), estimated slant (degrees), and perceptual gain (dimensionless).

[Add a complete data dictionary for every worksheet, MATLAB table, CSV file, and original experimental file format, including all estimation-task variables. Document missing-value codes, participant exclusions, and any manually performed processing steps.]

## 7. Reproducing manuscript results

| Result | Relevant script |
|---|---|
| Discrimination thresholds | `discrimination_analysis.m` |
| Empirical cue weights | `discrimination_analysis.m` |
| Estimated slant | `estimate_data_analysis.m` |
| Perceptual gain | `estimate_data_analysis.m` |
| Bayesian model fitting | `modelFit.m` |
| Prior-width analysis | `sigmaTest.m` |

[Add exact manuscript figure and panel numbers, statistical-test scripts or procedures, and instructions for reproducing all reported numerical results.]

## 8. Data formats

The original and manually organized datasets are currently stored in their original formats, including MATLAB and Excel files. [Add CSV equivalents for each MATLAB table and Excel worksheet, and document their filenames and correspondence to the original files.]

## 9. License and citation

License: [insert actual data and code license; specify third-party package licensing separately].

Repository DOI: [insert DOI of the revised Zenodo archive].

Publication: [insert final article citation and DOI when available].
