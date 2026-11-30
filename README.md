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

**Software requirements**

- MATLAB
- Statistics and Machine Learning Toolbox (`fitlme`, `compare`)

**File dependencies**

The script requires only `data_hlm_probit.mat` as its external data input. No additional data files are required.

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
| `slant_delta` | Slant-difference predictor | [±5 degrees] |
| `dist_delta` | Distance-difference predictor | 
| `perturb` | Cue perturbation predictor | 0 = unperturbed; [1 = perturbed] |
| `resp` | Binary discrimination response | [0 = wrong and 1 = correct] |
| `dist` | Viewing-distance condition | 0 = short, 90cm; 1 = long 180cm in the supplied analysis loop; verify coding in archived datasets |
| `stereo` | Stereo condition indicator, where present | [1 = present] |
| `texture` | Texture condition indicator, where present | [1 = present] |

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

Figure 1 and 2 are illustrative. 

discrimination_analysis.m : produces figure 3 and figure S1.

estimate_data_analysis.m: produces figure 4 and figure 5.

sigmaTest.m: produces figure 6 and figure S2.

## 8. Data formats

All raw experimental data and manually organized datasets are available in this repository and are retained in their original file formats, including MATLAB (.mat) and Excel (.xlsx) files. The original MATLAB analysis scripts used to process the experimental data, perform the analyses, and generate the figures presented in the manuscript are also provided, allowing readers to reproduce the results directly from the archived data.

## 9. Citation

Journal: Proceedings of the Royal Society B: Biological Sciences
Article DOI: [10.1098/rspb.XXXX.XXXX] 

