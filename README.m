# Random Forest-Based Daily Temperature Estimation in Southeastern Türkiye (1981–2025)

### A Multi-Provincial Machine Learning Assessment Using Meteorological, Temporal and Lagged Temperature Predictors

**Author: Ahmet Solmaz**

---

## Abstract

Daily air temperature is a fundamental atmospheric variable with important implications for climatological research, environmental assessment, agricultural systems and regional climate monitoring. The accurate estimation of daily mean air temperature requires the consideration of nonlinear interactions among meteorological variables and the temporal persistence of atmospheric conditions.

This study investigates the performance of Random Forest regression in estimating daily mean air temperature (T2M) across nine provinces in Southeastern Türkiye during the 1981–2025 period. The study area comprises Adıyaman, Batman, Diyarbakır, Gaziantep, Kilis, Mardin, Şanlıurfa, Siirt and Şırnak.

The analytical framework consists of four principal stages: exploratory data analysis, feature engineering and leakage assessment, chronological data partitioning with time-series cross-validation, and Random Forest model development and evaluation. The dataset includes 16,436 daily observations per province and five principal meteorological predictors: daily maximum temperature, daily minimum temperature, relative humidity, corrected precipitation and wind speed.

Two Random Forest configurations were evaluated. Model A incorporated contemporaneous meteorological variables and deterministic calendar predictors. Model B additionally included one-day, three-day and seven-day lagged temperature variables. Both models were implemented using the `ranger` algorithm with 250 trees and a minimum node size of five.

A chronological validation strategy was adopted, with the training period covering 8 January 1981–31 December 2015 and the independent testing period covering 1 January 2016–31 December 2025. Four expanding-window cross-validation folds were used during model development.

The results indicate high estimation performance across all nine provinces. Model B achieved RMSE values between 0.3849 °C and 0.4550 °C, while its R² values ranged from 0.9979 to 0.9987. Şırnak exhibited the lowest Model B RMSE (0.3849 °C) and MAE (0.2954 °C). Mardin demonstrated the largest RMSE improvement following the inclusion of lagged temperature predictors, with a reduction of 0.0121 °C.

Model B reduced RMSE in seven provinces, although slight increases occurred in Gaziantep and Siirt. Importantly, the magnitude of negative bias decreased in all nine provinces.

The findings demonstrate the potential of Random Forest regression for daily temperature estimation using meteorological and temporal predictors. Nevertheless, because the models incorporate same-day meteorological variables, the results are interpreted as daily temperature estimation rather than strict day-ahead forecasting.

**Keywords:** Random Forest, Machine Learning, Daily Temperature, Temperature Estimation, Southeastern Türkiye, Climate Variability, Meteorological Predictors, Time-Series Cross-Validation, `ranger`.

---

## 1. Introduction

Air temperature is one of the most important variables in climatological research. Its temporal and spatial variability influences atmospheric circulation, hydrological processes, agricultural productivity, ecosystem functioning and environmental conditions.

Daily temperature observations are particularly important because they provide detailed information about short-term atmospheric variability and seasonal thermal characteristics. However, the relationship between daily mean temperature and other meteorological variables is not necessarily linear. Temperature variability may be associated with complex interactions among maximum and minimum temperature, atmospheric humidity, precipitation, wind conditions and seasonal characteristics.

Conventional statistical techniques are useful for identifying linear relationships and temporal tendencies. Nevertheless, nonlinear relationships and interactions among several meteorological predictors may require more flexible modelling approaches.

Machine learning algorithms provide an alternative framework for representing these relationships. Random Forest regression is particularly useful because it combines multiple decision trees and can capture nonlinear relationships without requiring a predefined functional relationship between predictors and the response variable.

This research applies Random Forest regression to daily mean temperature estimation across nine provinces in Southeastern Türkiye over a 45-year period.

The study also investigates whether the inclusion of historical temperature information improves estimation performance and whether the contribution of lagged predictors differs among provincial climatic environments.

### 1.1. Research Objectives

The main objectives are:

1. To characterize the statistical distribution of daily meteorological variables across nine provinces.
2. To examine monthly and seasonal temperature variability.
3. To investigate relationships among temperature, precipitation, relative humidity and wind speed.
4. To construct meteorological, calendar and historical temperature predictors.
5. To assess the temporal integrity of the dataset and lagged variables.
6. To implement chronological training and testing procedures.
7. To compare two Random Forest configurations using independent testing observations.
8. To evaluate provincial differences in RMSE, MAE, R² and bias.
9. To investigate the contribution of historical temperature persistence to daily temperature estimation.

### 1.2. Research Questions

The research addresses the following questions:

- How do daily temperature characteristics differ among the nine provinces?
- Which meteorological variables exhibit the strongest statistical relationships with daily mean temperature?
- Does the inclusion of lagged temperature variables improve model performance?
- Are the improvements associated with lagged predictors consistent across all provinces?
- How accurately can Random Forest estimate daily mean temperature during an independent testing period?
- What methodological considerations are necessary when interpreting high model performance in meteorological estimation applications?

---

## 2. Study Area

The geographical scope includes nine provinces in Southeastern Türkiye:

| No. | Province |
|---:|---|
| 1 | Adıyaman |
| 2 | Batman |
| 3 | Diyarbakır |
| 4 | Gaziantep |
| 5 | Kilis |
| 6 | Mardin |
| 7 | Şanlıurfa |
| 8 | Siirt |
| 9 | Şırnak |

The study area contains spatial differences in elevation, topography, continentality and atmospheric conditions. These characteristics provide an opportunity to evaluate the performance of machine learning models under different regional thermal environments.

The provincial modelling strategy allows the estimation performance of each model configuration to be evaluated independently rather than relying exclusively on a single regional model.

---

## 3. Data and Variables

### 3.1. Temporal Coverage and Dataset Structure

The study covers the period 1981–2025.

| Parameter | Description |
|---|---|
| Study period | 1981–2025 |
| Geographical coverage | Southeastern Türkiye |
| Number of provinces | 9 |
| Daily observations per province | 16,436 |
| Total provincial observations | 147,924 |
| Target variable | T2M |
| Testing period | 2016–2025 |
| Testing observations per province | 3,653 |
| Modelling algorithm | Random Forest |
| R implementation | ranger |

The daily dataset was evaluated separately for each province.

### 3.2. Meteorological Variables

Six variables were included in the exploratory analysis.

| Variable | Description | Unit |
|---|---|---|
| T2M | Daily mean air temperature | °C |
| T2M_MAX | Daily maximum air temperature | °C |
| T2M_MIN | Daily minimum air temperature | °C |
| PRECTOTCORR | Corrected precipitation | mm/day |
| RH2M | Relative humidity at 2 m | % |
| WS10M | Wind speed at 10 m | m/s |

The target variable in both Random Forest configurations was daily mean temperature (T2M).

### 3.3. Predictor Groups

The predictors were organized into three categories.

**Contemporaneous meteorological predictors**

- T2M_MAX
- T2M_MIN
- RH2M
- PRECTOTCORR
- WS10M

**Historical temperature predictors**

- T2M_LAG1
- T2M_LAG3
- T2M_LAG7

**Calendar predictors**

- MONTH
- DOY

The historical predictors represent temperature observations from previous days, whereas the calendar variables represent deterministic temporal characteristics.

---

## 4. Methodological Framework

The research was implemented through four main analytical stages.

| Stage | Analytical component | Main purpose |
|---|---|---|
| Stage 4 | Exploratory Data Analysis | Characterization of meteorological variability |
| Stage 5 | Feature Engineering | Construction and assessment of predictors |
| Stage 6 | Temporal Validation | Chronological separation and cross-validation |
| Stage 7 | Random Forest Modelling | Model calibration and independent evaluation |

The subsequent figures provide visual documentation of the analytical workflow and model evaluation.

---

## 5. Stage 4 — Exploratory Data Analysis

### 5.1. Descriptive Statistical Assessment

The exploratory analysis identified substantial differences in daily mean temperature among the nine provinces.

Şanlıurfa recorded the highest mean T2M value at 17.58 °C, followed by Kilis at 17.03 °C. Adıyaman exhibited the lowest reported mean temperature at 10.84 °C, whereas the other provinces generally ranged between 14.67 °C and 15.94 °C.

The daily temperature extremes also demonstrated considerable regional variability.

| Province | Temperature characteristic | Value |
|---|---|---:|
| Kilis | Highest daily T2M_MAX | 48.45 °C |
| Şanlıurfa | Daily T2M_MAX | 48.01 °C |
| Siirt | Lowest daily T2M_MIN | -23.15 °C |
| Mardin | Daily T2M_MIN | -22.04 °C |
| Diyarbakır | Daily T2M_MIN | -21.69 °C |

The maximum observed daily temperature was 48.45 °C in Kilis, while the lowest daily minimum temperature was -23.15 °C in Siirt.

### 5.2. Daily Temperature Distributions

The temperature distribution figure illustrates the provincial differences in daily thermal characteristics.

![Figure 1. Daily temperature distributions across the nine provinces.](fig_s4_01_temperature_distributions.png)

**Figure 1.** Distribution of daily temperature variables across the study area. The figure provides a comparative representation of the provincial thermal distributions and their variability.

The observed extremes demonstrate that the study region contains substantial differences between warm and cold conditions. These differences are important when evaluating the transferability and stability of machine learning models across provinces.

### 5.3. Monthly Temperature Regimes

Monthly temperature characteristics reveal the seasonal structure of the regional climate.

![Figure 2. Monthly temperature regimes across the study area.](fig_s4_02_monthly_temperature_regime.png)

**Figure 2.** Monthly temperature characteristics across the nine provinces. The visualization supports the assessment of seasonal thermal differences and the timing of monthly temperature variability.

The monthly analysis provides the temporal context necessary for interpreting the calendar predictors included in the Random Forest models.

### 5.4. Seasonal Temperature Variability

Summer mean temperatures ranged from 22.83 °C in Adıyaman to 30.18 °C in Şanlıurfa.

Winter temperatures demonstrated a different spatial structure. Most provinces recorded winter mean temperatures between 5.08 °C and 6.11 °C, whereas Adıyaman exhibited a notably negative winter mean of -1.12 °C.

The seasonal values for Adıyaman were:

| Variable | Winter mean |
|---|---:|
| T2M | -1.12 °C |
| T2M_MAX | 3.40 °C |
| T2M_MIN | -4.72 °C |

![Figure 3. Seasonal T2M distributions across the nine provinces.](fig_s4_03_seasonal_t2m_boxplots.png)

**Figure 3.** Seasonal distributions of daily mean temperature. The figure illustrates differences in the thermal distributions of the provinces across the main seasons.

The results indicate that provincial differences are not limited to annual temperature averages. Seasonal thermal conditions also differ considerably within the study area.

### 5.5. Precipitation Characteristics

Daily precipitation exhibited a strongly asymmetric distribution.

The median PRECTOTCORR value was 0.00 mm in all nine provinces.

Mean daily precipitation ranged between 0.94 mm in Şanlıurfa and 1.33 mm in Batman.

The highest reported daily precipitation values were:

| Province | Maximum daily precipitation |
|---|---:|
| Kilis | 139.86 mm |
| Siirt | 103.78 mm |

The difference between the zero median and positive mean precipitation values reflects the intermittent nature of daily precipitation.

### 5.6. Relative Humidity and Wind Speed

| Variable | Province | Mean value |
|---|---|---:|
| RH2M | Şırnak | 47.90% |
| RH2M | Kilis | 61.92% |
| WS10M | Batman | 2.28 m/s |
| WS10M | Gaziantep | 4.08 m/s |

Kilis exhibited the highest mean relative humidity, whereas Şırnak recorded the lowest.

Gaziantep recorded the highest mean wind speed at 4.08 m/s, compared with 2.28 m/s in Batman.

These results demonstrate the spatial heterogeneity of the meteorological conditions represented in the dataset.

### 5.7. Pearson Correlation Analysis

Pearson correlation analysis was conducted to investigate linear relationships among the meteorological variables.

![Figure 4. Regional Pearson correlation matrix.](fig_s4_04_correlation_matrix_pearson.png)

**Figure 4.** Pearson correlation matrix of the regional meteorological variables.

The principal correlation results are presented below.

| Variable relationship | Pearson r |
|---|---:|
| T2M – T2M_MAX | 0.9915 |
| T2M – T2M_MIN | 0.9857 |
| T2M – RH2M | -0.8041 |
| RH2M – PRECTOTCORR | 0.4202 |

T2M exhibited exceptionally strong positive correlations with both maximum and minimum temperature.

The negative relationship between T2M and RH2M indicates that higher temperature conditions were generally associated with lower relative humidity in the regional dataset.

### 5.8. Spearman Correlation Analysis

Spearman correlation was used to assess monotonic associations among the meteorological variables.

| Variable relationship | Spearman ρ |
|---|---:|
| T2M – T2M_MAX | 0.9913 |
| T2M – T2M_MIN | 0.9856 |
| T2M – RH2M | -0.8009 |
| RH2M – PRECTOTCORR | 0.6298 |

The RH2M–PRECTOTCORR relationship showed a notable difference between Pearson and Spearman coefficients.

Pearson's coefficient was 0.4202, whereas Spearman's coefficient reached 0.6298. This suggests that the monotonic relationship between relative humidity and precipitation was stronger than the corresponding linear relationship.

The provincial correlation analysis also identified regional differences. For example, the Pearson correlation between T2M and RH2M in Adıyaman was -0.8318.

---

## 6. Stage 5 — Feature Engineering and Data Leakage Assessment

### 6.1. Construction of Lagged Temperature Variables

Historical temperature predictors were constructed to represent short-term thermal persistence.

The lagged predictors were defined as:

\[
T2M_{t-1}, \quad T2M_{t-3}, \quad T2M_{t-7}
\]

These variables represent temperature observations from one, three and seven days before the target observation.

![Figure 5. Lagged temperature persistence correlations.](fig_s5_01_lag_persistence_correlation.png)

**Figure 5.** Correlation structure of lagged temperature predictors across the nine provinces.

The observed correlation ranges were:

| Lag variable | Correlation range |
|---|---:|
| T2M_LAG1 | 0.9856–0.9915 |
| T2M_LAG3 | 0.9503–0.9702 |
| T2M_LAG7 | 0.9189–0.9464 |

The strongest temporal association occurred at the one-day lag. Correlation coefficients decreased with increasing temporal distance, although the seven-day lag remained strongly correlated with current daily temperature.

![Figure 6. Lagged temperature alignment for Diyarbakır.](fig_s5_02_lag_alignment_diyarbakir.png)

**Figure 6.** Illustration of the temporal alignment between daily temperature observations and lagged temperature predictors for Diyarbakır.

The lag structure provides additional information about the persistence of atmospheric temperature conditions and forms the basis of Model B.

### 6.2. Feature Contract

The predictor structure was defined as follows:

| Feature group | Variables | Role |
|---|---|---|
| Target | T2M | Response variable |
| Contemporaneous meteorological | T2M_MAX, T2M_MIN, RH2M, PRECTOTCORR, WS10M | Same-day predictors |
| Historical temperature | T2M_LAG1, T2M_LAG3, T2M_LAG7 | Previous-day information |
| Calendar | MONTH, DOY | Deterministic temporal predictors |

### 6.3. Leakage Audit

The temporal integrity assessment produced the following results:

| Audit parameter | Result |
|---|---:|
| Total observations per province | 16,436 |
| Non-unit temporal steps | 0 |
| Missing T2M_LAG1 observations | 1 |
| Missing T2M_LAG3 observations | 3 |
| Missing T2M_LAG7 observations | 7 |
| Model A training-ready observations | 12,783 |
| Model B training-ready observations | 12,776 |
| Model A test observations | 3,653 |
| Model B test observations | 3,653 |

The absence of non-unit temporal steps indicates that the daily observation sequence contained no detected gaps in the audited temporal index.

The expected missing lag values resulted from the construction of historical predictors at the beginning of the daily series.

The leakage audit was conducted to verify the temporal structure of the lagged predictors and the consistency of the modelling datasets.

**Important methodological distinction:** Lagged temperature variables represent historical observations. However, T2M_MAX, T2M_MIN, RH2M, PRECTOTCORR and WS10M are contemporaneous predictors. Therefore, the present experiment is a daily temperature estimation framework, not a strict day-ahead forecasting system.

---

## 7. Stage 6 — Temporal Data Partitioning and Cross-Validation

### 7.1. Chronological Train-Test Separation

The dataset was divided chronologically to preserve the temporal ordering of observations.

| Dataset | Start date | End date | Observations per province |
|---|---|---|---:|
| Training | 1981-01-08 | 2015-12-31 | 12,776 |
| Testing | 2016-01-01 | 2025-12-31 | 3,653 |

The training and testing periods did not overlap.

\[
\text{Overlap days}=0
\]

The chronological separation provides an independent evaluation period that occurs after the principal model training period.

### 7.2. Expanding-Window Time-Series Cross-Validation

Four expanding-window folds were implemented.

| Fold | Training period | Validation period | Training n | Validation n |
|---|---|---|---:|---:|
| Fold 1 | 1981–2002 | 2003–2005 | 8,028 | 1,096 |
| Fold 2 | 1981–2005 | 2006–2008 | 9,124 | 1,096 |
| Fold 3 | 1981–2008 | 2009–2011 | 10,220 | 1,095 |
| Fold 4 | 1981–2011 | 2012–2015 | 11,315 | 1,461 |

![Figure 7. Expanding-window time-series cross-validation.](fig_s6_01_tscv_expanding_windows.png)

**Figure 7.** Chronological structure of the expanding-window cross-validation procedure. Each fold progressively increases the training period while maintaining a subsequent validation period.

The expanding-window strategy preserves temporal ordering and avoids the random mixing of earlier and later observations.

### 7.3. Training-Test Temperature Difference

The testing period exhibited higher mean temperature than the training period across all nine provinces.

The reported difference ranged from:

- +1.13 °C in Şanlıurfa.
- +1.31 °C in Siirt.

![Figure 8. Training and testing period temperature differences.](fig_s6_02_train_test_t2m_shift.png)

**Figure 8.** Comparison of temperature conditions between the training and testing periods.

The positive temperature differences indicate that the testing period was warmer than the corresponding training-period reference means.

This temporal difference is important because model performance is evaluated under conditions that are not identical to the training-period average.

It also emphasizes the importance of chronological validation in climate-related machine learning applications.

---

## 8. Stage 7 — Random Forest Model Development

### 8.1. Random Forest Regression

Random Forest is an ensemble learning method that combines multiple decision trees to produce a regression estimate.

The prediction can be represented as:

\[
\hat{f}(x)=\frac{1}{B}\sum_{b=1}^{B}T_b(x)
\]

where:

- \(B\) is the number of decision trees.
- \(T_b(x)\) is the prediction generated by the \(b\)-th tree.
- \(\hat{f}(x)\) is the final ensemble estimate.

The modelling procedure was implemented using the `ranger` package in R.

### 8.2. Model A — Meteorological and Calendar Predictors

Model A incorporated the following variables:

- T2M_MAX
- T2M_MIN
- RH2M
- PRECTOTCORR
- WS10M
- MONTH
- DOY

This configuration was designed to estimate daily mean temperature using contemporaneous meteorological conditions and deterministic calendar information.

### 8.3. Model B — Meteorological, Calendar and Lagged Predictors

Model B included all Model A predictors and additionally incorporated:

- T2M_LAG1
- T2M_LAG3
- T2M_LAG7

The comparison between Model A and Model B was designed to evaluate whether historical temperature information provides additional estimation value.

### 8.4. Selected Hyperparameters

The final selected configurations were:

| Parameter | Model A | Model B |
|---|---:|---:|
| Algorithm | ranger | ranger |
| Number of trees | 250 | 250 |
| Minimum node size | 5 | 5 |
| mtry | 4 | 6 |

Three candidate `mtry` values were evaluated for each province-model combination.

The selected values generally produced the lowest mean cross-validation RMSE.

For example:

- Adıyaman Model B achieved a mean cross-validation RMSE of 0.4169.
- Şırnak Model A achieved a mean cross-validation RMSE of 0.3891.

### 8.5. Initial RMSE Comparison

![Figure 9. Initial Random Forest RMSE comparison.](fig_s7_01_rmse_comparison.png)

**Figure 9.** Comparison of Random Forest RMSE results across the provincial modelling configurations.

![Figure 10. Difference in RMSE between Model B and Model A.](fig_s7_03_model_delta_rmse.png)

**Figure 10.** Provincial differences in RMSE following the inclusion of lagged temperature predictors. Negative differences indicate lower RMSE in Model B, whereas positive differences indicate lower RMSE in Model A.

---

## 9. Model Evaluation and Statistical Metrics

Model performance was evaluated using four principal metrics.

### 9.1. Root Mean Square Error

\[
RMSE=
\sqrt{
\frac{1}{n}\sum_{i=1}^{n}(y_i-\hat{y}_i)^2
}
\]

RMSE measures the magnitude of estimation errors while assigning greater weight to larger errors.

### 9.2. Mean Absolute Error

\[
MAE=
\frac{1}{n}\sum_{i=1}^{n}|y_i-\hat{y}_i|
\]

MAE represents the average absolute difference between observed and estimated temperature.

### 9.3. Coefficient of Determination

\[
R^2=
1-
\frac{\sum_{i=1}^{n}(y_i-\hat{y}_i)^2}
{\sum_{i=1}^{n}(y_i-\bar{y})^2}
\]

R² measures the proportion of observed variation represented by the model.

### 9.4. Mean Bias Error

\[
Bias=
\frac{1}{n}\sum_{i=1}^{n}(\hat{y}_i-y_i)
\]

Negative values indicate systematic underestimation under this definition.

---

## 10. Comparative Model Performance

### 10.1. Provincial Performance Results

The independent testing results for the two Random Forest configurations are presented below.

| Province | RMSE A | RMSE B | ΔRMSE | MAE A | MAE B | R² A | R² B | Bias A | Bias B |
|---|---:|---:|---:|---:|---:|---:|---:|---:|---:|
| Adıyaman | 0.4482 | 0.4408 | -0.0075 | 0.3342 | 0.3376 | 0.9982 | 0.9982 | -0.1058 | -0.0742 |
| Batman | 0.4218 | 0.4193 | -0.0025 | 0.3300 | 0.3270 | 0.9986 | 0.9986 | -0.0927 | -0.0567 |
| Diyarbakır | 0.4330 | 0.4259 | -0.0072 | 0.3314 | 0.3301 | 0.9985 | 0.9985 | -0.0859 | -0.0456 |
| Gaziantep | 0.4196 | 0.4209 | +0.0014 | 0.3203 | 0.3260 | 0.9983 | 0.9982 | -0.0535 | -0.0205 |
| Kilis | 0.4122 | 0.4114 | -0.0007 | 0.3128 | 0.3168 | 0.9979 | 0.9979 | -0.0409 | -0.0113 |
| Mardin | 0.4671 | 0.4550 | -0.0121 | 0.3617 | 0.3534 | 0.9981 | 0.9982 | -0.0807 | -0.0411 |
| Şanlıurfa | 0.4012 | 0.3910 | -0.0102 | 0.3062 | 0.3006 | 0.9986 | 0.9986 | -0.0940 | -0.0556 |
| Siirt | 0.4107 | 0.4154 | +0.0047 | 0.3171 | 0.3201 | 0.9986 | 0.9985 | -0.0772 | -0.0462 |
| Şırnak | 0.3860 | 0.3849 | -0.0011 | 0.2955 | 0.2954 | 0.9987 | 0.9987 | -0.0692 | -0.0426 |

*RMSE, MAE and Bias are expressed in °C. ΔRMSE = RMSE(Model B) − RMSE(Model A).*

### 10.2. RMSE Comparison

![Figure 11. Provincial RMSE comparison between Model A and Model B.](fig_s8_01_rmse_comparison.png)

**Figure 11.** Comparative RMSE performance of the two Random Forest configurations across the nine provinces.

Model B reduced RMSE in seven of the nine provinces.

The largest improvement was observed in Mardin:

\[
0.4671-0.4550=0.0121\ ^\circ C
\]

Şanlıurfa exhibited the second-largest improvement:

\[
0.4012-0.3910=0.0102\ ^\circ C
\]

Adıyaman and Diyarbakır also showed reductions in RMSE.

However, Model B did not improve RMSE in every province. RMSE increased from 0.4196 °C to 0.4209 °C in Gaziantep and from 0.4107 °C to 0.4154 °C in Siirt.

These differences indicate that the contribution of historical temperature predictors varies among provinces.

### 10.3. MAE Comparison

![Figure 12. Provincial MAE comparison between Model A and Model B.](fig_s8_02_mae_comparison.png)

**Figure 12.** Comparison of mean absolute estimation errors across the provincial models.

The lowest Model B MAE was obtained in Şırnak at 0.2954 °C.

Şanlıurfa followed with 0.3006 °C, whereas Mardin recorded the highest Model B MAE at 0.3534 °C.

Model B reduced MAE in Batman, Diyarbakır, Mardin and Şanlıurfa.

In Adıyaman, Gaziantep, Kilis and Siirt, MAE increased slightly.

The comparison indicates that the effect of lagged predictors depends on the error metric and the provincial model configuration.

### 10.4. R² Comparison

![Figure 13. Provincial R-squared comparison between Model A and Model B.](fig_s8_03_r2_comparison.png)

**Figure 13.** Coefficient of determination for the two Random Forest configurations.

The R² values ranged from 0.9979 to 0.9987.

Şırnak achieved the highest reported value of 0.9987.

The results indicate that both configurations represented a very large proportion of the observed daily mean temperature variability during the testing period.

Nevertheless, these high values should be interpreted in relation to the predictor structure, particularly the inclusion of same-day maximum and minimum temperature variables.

### 10.5. Model Performance Difference Heatmap

![Figure 14. Model B minus Model A performance difference heatmap.](fig_s8_04_delta_heatmap_modelB_minus_A.png)

**Figure 14.** Heatmap of the differences between Model B and Model A. The figure provides a comparative overview of the provincial changes in model performance after incorporating lagged temperature predictors.

The heatmap facilitates the identification of provinces where the additional historical temperature predictors improved or slightly reduced model performance.

### 10.6. Bias Assessment

The bias results are summarized below.

| Province | Bias A | Bias B |
|---|---:|---:|
| Adıyaman | -0.1058 | -0.0742 |
| Batman | -0.0927 | -0.0567 |
| Diyarbakır | -0.0859 | -0.0456 |
| Gaziantep | -0.0535 | -0.0205 |
| Kilis | -0.0409 | -0.0113 |
| Mardin | -0.0807 | -0.0411 |
| Şanlıurfa | -0.0940 | -0.0556 |
| Siirt | -0.0772 | -0.0462 |
| Şırnak | -0.0692 | -0.0426 |

All reported bias values were negative, indicating systematic underestimation.

Model B reduced the absolute magnitude of bias in every province.

The most notable improvements occurred in Adıyaman, Batman, Diyarbakır and Mardin.

These findings demonstrate that bias reduction and overall error reduction are not identical. Model B improved bias in all provinces, but did not reduce RMSE and MAE universally.

---

## 11. Feature Importance and Model Interpretation

Feature importance analysis provides an additional perspective on the predictor structure of the Random Forest models.

The repository includes comparative importance visualizations for the two model configurations.

![Figure 15. Comparative feature importance between Model A and Model B.](fig_s9_01_importance_comparison_AB.png)

**Figure 15.** Comparison of predictor importance across the two Random Forest configurations.

![Figure 16. Feature importance heatmap for Model B.](fig_s9_02_importance_heatmap_ModelB.png)

**Figure 16.** Provincial feature importance patterns for Model B.

The inclusion of lagged temperature predictors allows the importance of historical thermal information to be examined alongside contemporaneous meteorological variables.

Feature importance should be interpreted as a measure of predictive contribution within the fitted model. It does not establish causal relationships between meteorological variables and daily mean temperature.

---

## 12. Additional Model Diagnostics

### 12.1. Seasonal RMSE Distribution

![Figure 17. Seasonal RMSE distribution.](fig_s10_01_seasonal_rmse_boxplot.png)

**Figure 17.** Distribution of seasonal RMSE values. The figure provides a diagnostic perspective on the variability of model error across seasonal conditions.

Seasonal evaluation is important because model performance may differ between warm and cold periods.

### 12.2. Seasonal Model Difference

![Figure 18. Seasonal difference heatmap.](fig_s10_02_seasonal_delta_heatmap.png)

**Figure 18.** Seasonal heatmap of the differences between the two model configurations.

This visualization provides a framework for examining whether the contribution of lagged temperature predictors changes across seasonal conditions.

### 12.3. Residual Distribution

![Figure 19. Residual distribution.](fig_s11_01_residual_distribution.png)

**Figure 19.** Distribution of model residuals. Residual analysis is used to examine the distribution and potential asymmetry of estimation errors.

### 12.4. Residual Autocorrelation

![Figure 20. Residual autocorrelation at lag one.](fig_s11_02_residual_acf_lag1.png)

**Figure 20.** Autocorrelation structure of model residuals at lag one.

Residual autocorrelation is an important diagnostic because high temporal dependence in prediction errors may indicate that some time-dependent structure remains unexplained.

### 12.5. Warm and Cold Temperature Regimes

![Figure 21. Warm and cold regime RMSE comparison.](fig_s11_03_warm_cold_regime_rmse.png)

**Figure 21.** Comparison of model RMSE under warm and cold temperature regimes.

The evaluation of different thermal regimes provides additional information about the consistency of model performance under contrasting temperature conditions.

### 12.6. Observed and Estimated Temperature in 2024

![Figure 22. Observed versus estimated temperature during 2024.](fig_s11_04_observed_vs_predicted_2024.png)

**Figure 22.** Comparison of observed and estimated daily mean temperature during 2024.

The observed-versus-estimated comparison provides a visual assessment of how closely the model reproduces daily temperature variability during an individual year within the independent testing period.

---

## 13. Provincial Interpretation

### 13.1. Adıyaman

Adıyaman recorded an RMSE reduction from 0.4482 °C in Model A to 0.4408 °C in Model B.

The absolute bias decreased from 0.1058 °C to 0.0742 °C.

The province also exhibited a distinctive winter thermal structure, with a mean T2M value of -1.12 °C.

These results indicate that the inclusion of historical temperature information improved RMSE and reduced systematic underestimation.

### 13.2. Batman

Batman achieved an RMSE of 0.4193 °C and an MAE of 0.3270 °C under Model B.

Both metrics improved slightly compared with Model A.

The province also recorded the lowest mean wind speed at 2.28 m/s.

The results indicate a modest but consistent improvement in the principal error metrics following the inclusion of lagged predictors.

### 13.3. Diyarbakır

Model B reduced RMSE from 0.4330 °C to 0.4259 °C.

MAE decreased from 0.3314 °C to 0.3301 °C.

The bias magnitude also decreased from 0.0859 °C to 0.0456 °C.

These results demonstrate that historical temperature predictors contributed to improved daily temperature estimation in Diyarbakır.

### 13.4. Gaziantep

Gaziantep exhibited a slight increase in RMSE, from 0.4196 °C to 0.4209 °C.

MAE increased from 0.3203 °C to 0.3260 °C.

However, the absolute bias decreased from 0.0535 °C to 0.0205 °C.

This demonstrates that Model B improved systematic bias despite a slight deterioration in the absolute error metrics.

### 13.5. Kilis

Kilis recorded the highest daily maximum temperature at 48.45 °C and the highest mean relative humidity at 61.92%.

Model B achieved an RMSE of 0.4114 °C, compared with 0.4122 °C in Model A.

The absolute bias decreased from 0.0409 °C to 0.0113 °C.

The RMSE improvement was relatively small, but the reduction in bias was more pronounced.

### 13.6. Mardin

Mardin recorded the highest RMSE among the nine provinces under both model configurations.

However, it also exhibited the largest improvement following the inclusion of lagged predictors.

RMSE decreased from 0.4671 °C to 0.4550 °C, while MAE decreased from 0.3617 °C to 0.3534 °C.

These results indicate that historical temperature information provided the greatest RMSE improvement in Mardin.

### 13.7. Şanlıurfa

Şanlıurfa recorded the highest mean daily temperature at 17.58 °C and the highest mean summer temperature at 30.18 °C.

Model B achieved an RMSE of 0.3910 °C and an MAE of 0.3006 °C.

The RMSE reduction relative to Model A was 0.0102 °C.

The results indicate that lagged temperature predictors improved the estimation of daily mean temperature in Şanlıurfa.

### 13.8. Siirt

Siirt recorded the lowest daily minimum temperature in the study at -23.15 °C.

Model B exhibited a slight increase in RMSE, from 0.4107 °C to 0.4154 °C.

Nevertheless, the absolute bias decreased from 0.0772 °C to 0.0462 °C.

This result illustrates that the reduction of systematic bias does not necessarily lead to a reduction in RMSE.

### 13.9. Şırnak

Şırnak achieved the best overall Model B performance according to RMSE and MAE.

| Metric | Model B |
|---|---:|
| RMSE | 0.3849 °C |
| MAE | 0.2954 °C |
| R² | 0.9987 |
| Bias | -0.0426 °C |

Şırnak also exhibited the lowest mean relative humidity at 47.90%.

The combination of low RMSE, low MAE and high R² indicates strong estimation performance during the independent testing period.

---

## 14. Discussion

The findings demonstrate that Random Forest regression can represent complex statistical relationships between daily mean temperature and meteorological predictors across the nine provinces.

The exceptionally strong correlations between T2M and T2M_MAX (r = 0.9915) and between T2M and T2M_MIN (r = 0.9857) indicate that contemporaneous thermal variables contain substantial information about the target variable.

The strong negative association between T2M and RH2M (r = -0.8041) further demonstrates the importance of atmospheric moisture conditions in the regional temperature structure.

The lagged correlation analysis revealed substantial temporal persistence in daily temperature. The one-day lag correlation ranged from 0.9856 to 0.9915, while the seven-day lag correlation remained between 0.9189 and 0.9464.

This temporal persistence provides a statistical justification for including historical temperature predictors in Model B.

Nevertheless, the comparison between Model A and Model B revealed that the contribution of lagged variables was not spatially uniform.

Model B reduced RMSE in seven provinces, while slight increases occurred in Gaziantep and Siirt. The largest improvement was observed in Mardin, followed by Şanlıurfa.

The bias results provided an additional perspective. Model B reduced the magnitude of negative bias in all nine provinces, even though RMSE and MAE did not improve universally.

The chronological validation strategy also represents an important methodological component. The use of a later independent testing period provides a more realistic temporal evaluation than randomly mixing observations from different years.

However, the exceptionally high R² values should be interpreted in relation to the predictor structure. The inclusion of same-day maximum and minimum temperature variables provides highly informative information about daily mean temperature.

Consequently, the results demonstrate strong estimation performance under the defined predictor availability conditions, rather than independent future forecasting capability.

---

## 15. Limitations

Several limitations should be considered when interpreting the findings.

First, the models incorporate contemporaneous meteorological variables, including T2M_MAX and T2M_MIN. Therefore, the present modelling framework represents daily temperature estimation rather than strict day-ahead forecasting.

Second, the strong statistical relationships between the target variable and contemporaneous temperature predictors contribute to the high R² values.

Third, the analysis covers nine provinces in Southeastern Türkiye. The findings should not automatically be generalized to other geographical regions without additional validation.

Fourth, Random Forest performance may vary according to predictor selection, hyperparameter configuration and temporal conditions.

Fifth, feature importance represents predictive contribution within the fitted model and should not be interpreted as evidence of causality.

Finally, the addition of lagged temperature predictors does not guarantee improvements in every performance metric or province.

---

## 16. Future Research Directions

Future research may extend the present framework through:

- Strict day-ahead temperature forecasting using only previously available predictors.
- Comparison of Random Forest with XGBoost and Support Vector Regression.
- Seasonal and extreme-temperature-specific model evaluation.
- SHAP-based interpretation of predictor contributions.
- Permutation-based feature importance analysis.
- Probabilistic temperature estimation and prediction intervals.
- Evaluation of model stability under different climatic periods.
- Application of the framework to additional geographical regions.

These extensions could provide a more comprehensive understanding of machine learning applications in regional climatological research.

---

## 17. Conclusion

This study investigated Random Forest regression for daily mean temperature estimation across nine provinces in Southeastern Türkiye during 1981–2025.

The analytical framework combined exploratory data analysis, feature engineering, temporal integrity assessment, expanding-window cross-validation and independent model evaluation.

The results demonstrated strong estimation performance across all nine provinces. Model B achieved RMSE values ranging from 0.3849 °C to 0.4550 °C and R² values between 0.9979 and 0.9987.

Şırnak achieved the lowest Model B RMSE and MAE, while Mardin exhibited the largest RMSE reduction following the inclusion of historical temperature predictors.

The comparison revealed that Model B reduced RMSE in seven provinces. However, the improvements were not universal, highlighting the importance of evaluating machine learning models at the provincial scale.

Model B also reduced the magnitude of negative bias across all nine provinces.

Overall, the findings demonstrate the potential of Random Forest regression for estimating daily mean temperature using meteorological, calendar and historical temperature predictors.

The study also emphasizes the importance of chronological validation, explicit temporal integrity assessment and scientifically cautious interpretation of model performance.

---

## 18. Repository Structure

The repository contains the R scripts and visual outputs associated with the analytical workflow.

```text
Random-Forest-Based-Daily-Temperature-Prediction/
│
├── README.md
│
├── code1..R
├── code2..R
├── code3..R
├── code4..R
├── code5..R
├── code6..R
├── code7..R
│
├── fig_s4_01_temperature_distributions.png
├── fig_s4_02_monthly_temperature_regime.png
├── fig_s4_03_seasonal_t2m_boxplots.png
├── fig_s4_04_correlation_matrix_pearson.png
│
├── fig_s5_01_lag_persistence_correlation.png
├── fig_s5_02_lag_alignment_diyarbakir.png
│
├── fig_s6_01_tscv_expanding_windows.png
├── fig_s6_02_train_test_t2m_shift.png
│
├── fig_s7_01_rmse_comparison.png
├── fig_s7_03_model_delta_rmse.png
│
├── fig_s8_01_rmse_comparison.png
├── fig_s8_02_mae_comparison.png
├── fig_s8_03_r2_comparison.png
├── fig_s8_04_delta_heatmap_modelB_minus_A.png
│
├── fig_s9_01_importance_comparison_AB.png
├── fig_s9_02_importance_heatmap_ModelB.png
│
├── fig_s10_01_seasonal_rmse_boxplot.png
├── fig_s10_02_seasonal_delta_heatmap.png
│
├── fig_s11_01_residual_distribution.png
├── fig_s11_02_residual_acf_lag1.png
├── fig_s11_03_warm_cold_regime_rmse.png
└── fig_s11_04_observed_vs_predicted_2024.png
