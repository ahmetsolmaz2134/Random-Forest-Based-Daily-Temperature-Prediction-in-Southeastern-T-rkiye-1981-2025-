
# Random Forest-Based Daily Temperature Estimation in Southeastern Türkiye (1981–2025)

**Author:** Ahmet Solmaz  
**Research Area:** Climatology, Atmospheric Sciences, Machine Learning  
**Study Period:** 1981–2025  
**Study Region:** Southeastern Türkiye  
**Model:** Random Forest Regression (`ranger`)  
**Programming Language:** R  

---

## Abstract

Daily air temperature is a fundamental atmospheric variable with important implications for climatological research, environmental assessment, agricultural systems, and regional climate monitoring. Accurate estimation of daily mean air temperature is particularly important for understanding regional thermal characteristics and evaluating the relationships between different meteorological variables.

This study investigates the performance of Random Forest regression in estimating daily mean air temperature (T2M) across nine provinces in Southeastern Türkiye during the period 1981–2025. The study area comprises Adıyaman, Batman, Diyarbakır, Gaziantep, Kilis, Mardin, Şanlıurfa, Siirt, and Şırnak.

Daily meteorological observations were examined through exploratory data analysis, temporal feature engineering, correlation analysis, and leakage auditing. Two Random Forest configurations were evaluated. Model A incorporated contemporaneous meteorological predictors, whereas Model B additionally included historical temperature lag variables (1, 3, and 7 days).

A chronological training–testing strategy was implemented, with the training period covering 1981–2015 and the independent testing period covering 2016–2025. Expanding-window time-series cross-validation was also used during model tuning.

The results indicate that both configurations achieved high estimation performance. Test-period RMSE values ranged from 0.3860 to 0.4671 °C for Model A and from 0.3849 to 0.4550 °C for Model B. The coefficient of determination ranged from 0.9979 to 0.9987 across the evaluated models.

Model B produced lower RMSE values in seven of the nine provinces, although the improvement was not universal. These findings demonstrate the potential contribution of historical temperature information to daily temperature estimation while highlighting the importance of temporal validation and careful interpretation of model performance.

**Keywords:** Random Forest, machine learning, daily temperature estimation, temperature variability, Southeastern Türkiye, climatology, time-series validation.

---

## 1. Introduction

Air temperature is one of the most important variables in climatological research because it influences atmospheric processes, hydrological conditions, agricultural productivity, ecosystem dynamics, and environmental sustainability.

Changes in daily temperature characteristics can provide valuable information about regional climate variability and the development of thermal extremes. Therefore, reliable temperature estimation approaches are useful for both climatological investigations and environmental applications.

Machine learning techniques have increasingly been applied to meteorological estimation problems because they can represent nonlinear relationships among atmospheric variables without requiring the specification of a fixed parametric relationship.

Among these approaches, Random Forest regression is particularly useful because it combines multiple decision trees and can represent complex interactions between predictor variables.

However, model evaluation in meteorological time series requires particular attention. Randomly assigning observations to training and testing datasets may introduce temporal dependence and provide an unrealistic assessment of model performance.

For this reason, the present study employs chronological data partitioning and expanding-window cross-validation to evaluate Random Forest models using historical meteorological observations.

The research focuses on nine provinces in Southeastern Türkiye and examines whether incorporating historical temperature information improves the estimation of daily mean air temperature.

### 1.1. Research Objectives

The main objectives are:

1. To investigate the daily temperature characteristics of nine provinces in Southeastern Türkiye.
2. To examine the relationships between daily mean temperature and other meteorological variables.
3. To construct historical temperature lag predictors.
4. To develop two Random Forest regression configurations.
5. To evaluate model performance using chronological training and testing periods.
6. To compare model performance across the nine provinces.
7. To investigate the contribution of historical temperature information to daily temperature estimation.
8. To assess the limitations of the modelling framework and its potential applications in regional climatological research.

### 1.2. Research Questions

The study addresses the following research questions:

- How do daily temperature characteristics differ among the nine provinces?
- How strongly is daily mean temperature associated with maximum and minimum temperature?
- Does incorporating historical temperature information improve estimation performance?
- Are model performance differences consistent across provinces?
- How does chronological validation influence the interpretation of model performance?

---

## 2. Study Area

The study covers nine provinces located in Southeastern Türkiye:

- Adıyaman
- Batman
- Diyarbakır
- Gaziantep
- Kilis
- Mardin
- Şanlıurfa
- Siirt
- Şırnak

These provinces represent different geographical and climatic conditions within the broader Southeastern Anatolian region.

Differences in elevation, topography, continental influences, and regional atmospheric conditions contribute to spatial variations in temperature and precipitation.

The inclusion of nine provinces provides an opportunity to compare the performance of machine learning models across different regional thermal environments.

---

## 3. Data and Variables

### 3.1. Study Period and Temporal Resolution

The analysis covers the period 1981–2025.

Daily meteorological observations were used to construct the modelling dataset.

The complete dataset contains 16,436 daily observations per province before the additional lag-related exclusions.

The independent testing period covers 2016–2025.

### 3.2. Meteorological Variables

The following meteorological variables were considered:

| Variable | Description | Unit |
|---|---|---|
| T2M | Daily mean air temperature | °C |
| T2M_MAX | Daily maximum air temperature | °C |
| T2M_MIN | Daily minimum air temperature | °C |
| PRECTOTCORR | Corrected precipitation | mm |
| RH2M | Relative humidity at 2 m | % |
| WS10M | Wind speed at 10 m | m/s |

T2M was selected as the target variable.

The remaining meteorological variables were evaluated as predictors.

### 3.3. Predictor Configuration

Two predictor configurations were constructed.

**Model A: Meteorological Predictors**

- T2M_MAX
- T2M_MIN
- RH2M
- PRECTOTCORR
- WS10M
- MONTH
- DOY

**Model B: Meteorological Predictors and Historical Temperature**

Model B includes the predictors used in Model A, together with:

- T2M_LAG1
- T2M_LAG3
- T2M_LAG7

These lag variables represent historical daily mean temperature values from one, three, and seven days earlier.

MONTH and DOY represent deterministic calendar information.

**Important methodological distinction:** Because the models include same-day maximum and minimum temperature, the present framework estimates daily mean temperature using contemporaneous meteorological information. It should not be interpreted as a purely operational day-ahead forecasting system.

---

## 4. Methodology

### 4.1. Exploratory Data Analysis

Exploratory data analysis was conducted to examine the distribution, variability, and temporal characteristics of the meteorological variables.

The analysis included:

- Descriptive statistical analysis.
- Provincial temperature comparisons.
- Monthly temperature characteristics.
- Seasonal temperature distributions.
- Pearson correlation analysis.
- Spearman rank correlation analysis.

The descriptive statistics were used to identify regional differences in temperature, precipitation, humidity, and wind speed.

### 4.2. Correlation Analysis

Pearson correlation coefficients were used to examine linear relationships between meteorological variables.

Spearman rank correlation coefficients were additionally calculated to evaluate monotonic associations.

The correlation coefficient is expressed as:

\[
r = \frac{\operatorname{Cov}(X,Y)}{\sigma_X \sigma_Y}
\]

where \(X\) and \(Y\) represent two meteorological variables.

### 4.3. Feature Engineering

Historical temperature information was incorporated through lag variables.

The lagged predictors were defined as:

\[
T2M_{t-1}, \quad T2M_{t-3}, \quad T2M_{t-7}
\]

These variables represent the temperature conditions observed one, three, and seven days before the target observation.

Lag construction was performed separately for each province to preserve the chronological structure of the observations.

### 4.4. Data Leakage Audit

A leakage audit was conducted to examine the temporal structure and validity of the predictor variables.

The audit confirmed:

- 16,436 original observations per province.
- Zero non-unit daily time steps.
- One missing value generated by the 1-day lag.
- Three missing values generated by the 3-day lag.
- Seven missing values generated by the 7-day lag.

The resulting training-ready observation counts were:

| Configuration | Training-ready observations |
|---|---:|
| Model A | 12,783 |
| Model B | 12,776 |

The independent test dataset contained 3,653 observations per province for both configurations.

The minimum test date associated with the 1-day lag was 2016-01-01.

Historical lag variables were constructed using preceding observations rather than future information.

### 4.5. Chronological Training and Testing

A chronological data partition was implemented to prevent the use of future observations during model training.

| Dataset | Period | Observations per province |
|---|---|---:|
| Training | 1981-01-08 to 2015-12-31 | 12,776 |
| Testing | 2016-01-01 to 2025-12-31 | 3,653 |

The temporal overlap between training and testing periods was zero.

The testing period was kept independent from model training and was used for final performance evaluation.

### 4.6. Expanding-Window Time-Series Cross-Validation

An expanding-window validation strategy was implemented during model tuning.

The validation structure consisted of four chronological folds.

| Fold | Training Period | Validation Period | Training Observations | Validation Observations |
|---|---|---|---:|---:|
| 1 | 1981–2002 | 2003–2005 | 8,028 | 1,096 |
| 2 | 1981–2005 | 2006–2008 | 9,124 | 1,096 |
| 3 | 1981–2008 | 2009–2011 | 10,220 | 1,095 |
| 4 | 1981–2011 | 2012–2015 | 11,315 | 1,461 |

The training window expanded progressively, allowing the models to be evaluated using increasingly longer historical records.

### 4.7. Random Forest Regression

Random Forest regression was implemented using the `ranger` package in R.

The method constructs multiple decision trees and combines their predictions to generate a final estimate.

The general prediction equation can be expressed as:

\[
\hat{y}(x) =
\frac{1}{B}
\sum_{b=1}^{B} T_b(x)
\]

where:

- \(\hat{y}(x)\) is the estimated temperature.
- \(B\) represents the number of trees.
- \(T_b(x)\) represents the prediction of the individual tree.

The selected model parameters were:

| Parameter | Model A | Model B |
|---|---:|---:|
| Algorithm | ranger | ranger |
| Number of trees | 250 | 250 |
| Minimum node size | 5 | 5 |
| mtry | 4 | 6 |

Three candidate mtry values were evaluated for each province and model configuration during cross-validation.

The selected values were mtry = 4 for Model A and mtry = 6 for Model B.

---

## 5. Results

### 5.1. Descriptive Characteristics of Daily Meteorological Variables

The exploratory analysis revealed substantial differences in daily temperature characteristics among the nine provinces.

Şanlıurfa exhibited the highest mean T2M value, reaching 17.58 °C, followed by Kilis with 17.03 °C.

Adıyaman recorded the lowest mean T2M value at 10.84 °C.

The highest daily maximum temperature was observed in Kilis at 48.45 °C, followed by Şanlıurfa at 48.01 °C.

The lowest daily minimum temperatures were recorded in Siirt (-23.15 °C), Mardin (-22.04 °C), and Diyarbakır (-21.69 °C).

Daily precipitation distributions were strongly characterized by zero values. The median daily PRECTOTCORR was 0.00 mm in all nine provinces.

Mean daily precipitation ranged from 0.94 mm in Şanlıurfa to 1.33 mm in Batman.

The highest daily precipitation value was observed in Kilis at 139.86 mm, followed by Siirt at 103.78 mm.

Mean relative humidity ranged from 47.90% in Şırnak to 61.92% in Kilis.

Mean wind speed ranged from 2.28 m/s in Batman to 4.08 m/s in Gaziantep.

These findings demonstrate the spatial variability of meteorological conditions across the study region.

### 5.2. Monthly and Seasonal Temperature Characteristics

Seasonal temperature analysis revealed substantial differences between the provinces.

Mean summer temperatures ranged from 22.83 °C in Adıyaman to 30.18 °C in Şanlıurfa.

Winter temperatures also demonstrated considerable spatial variation.

Mean winter temperatures ranged between 5.08 and 6.11 °C in Şanlıurfa and Kilis, whereas Adıyaman recorded a winter mean of -1.12 °C.

For Adıyaman, the winter mean maximum temperature was 3.40 °C, while the mean minimum temperature was -4.72 °C.

These differences indicate that regional thermal conditions are not spatially uniform across Southeastern Türkiye.

### 5.3. Correlation Analysis

The regional correlation analysis identified strong associations between daily mean temperature and the maximum and minimum temperature variables.

The Pearson correlation between T2M and T2M_MAX was 0.9915.

The Pearson correlation between T2M and T2M_MIN was 0.9857.

The corresponding Spearman coefficients were 0.9913 and 0.9856, respectively.

A strong negative relationship was observed between T2M and RH2M.

The Pearson coefficient was -0.8041, while the Spearman coefficient was -0.8009.

The relationship between relative humidity and precipitation was positive.

The Spearman correlation was 0.6298, compared with a Pearson coefficient of 0.4202.

The difference between these two coefficients suggests that the association between humidity and precipitation may not be adequately represented by a purely linear relationship.

For Adıyaman, the province-specific Pearson correlation between T2M and RH2M was -0.8318.

### 5.4. Historical Temperature Persistence

The lag correlation analysis demonstrated strong temporal persistence in daily mean temperature.

The correlation ranges across the nine provinces were:

| Lag Variable | Minimum Correlation | Maximum Correlation |
|---|---:|---:|
| T2M_LAG1 | 0.9856 | 0.9915 |
| T2M_LAG3 | 0.9503 | 0.9702 |
| T2M_LAG7 | 0.9189 | 0.9464 |

The strongest relationships were generally observed at shorter temporal lags.

Adıyaman exhibited the lowest lag correlations, whereas Diyarbakır and Batman generally demonstrated higher persistence.

These results indicate that historical temperature information contains substantial information about subsequent daily temperature conditions.

### 5.5. Random Forest Model Performance

The independent test-period results are presented below.

All RMSE, MAE, and bias values are expressed in °C.

| Province | RMSE A | RMSE B | MAE A | MAE B | R² A | R² B |
|---|---:|---:|---:|---:|---:|---:|
| Adıyaman | 0.4482 | 0.4408 | 0.3342 | 0.3376 | 0.9982 | 0.9982 |
| Batman | 0.4218 | 0.4193 | 0.3300 | 0.3270 | 0.9986 | 0.9986 |
| Diyarbakır | 0.4330 | 0.4259 | 0.3314 | 0.3301 | 0.9985 | 0.9985 |
| Gaziantep | 0.4196 | 0.4209 | 0.3203 | 0.3260 | 0.9983 | 0.9982 |
| Kilis | 0.4122 | 0.4114 | 0.3128 | 0.3168 | 0.9979 | 0.9979 |
| Mardin | 0.4671 | 0.4550 | 0.3617 | 0.3534 | 0.9981 | 0.9982 |
| Şanlıurfa | 0.4012 | 0.3910 | 0.3062 | 0.3006 | 0.9986 | 0.9986 |
| Siirt | 0.4107 | 0.4154 | 0.3171 | 0.3201 | 0.9986 | 0.9985 |
| Şırnak | 0.3860 | 0.3849 | 0.2955 | 0.2954 | 0.9987 | 0.9987 |

### 5.6. RMSE-Based Model Comparison

The difference in RMSE was calculated as:

\[
\Delta RMSE = RMSE_B - RMSE_A
\]

Negative values indicate that Model B achieved lower RMSE than Model A.

| Province | ΔRMSE (B − A) | Better Configuration |
|---|---:|---|
| Adıyaman | -0.0075 | Model B |
| Batman | -0.0025 | Model B |
| Diyarbakır | -0.0072 | Model B |
| Gaziantep | +0.0014 | Model A |
| Kilis | -0.0007 | Model B |
| Mardin | -0.0121 | Model B |
| Şanlıurfa | -0.0102 | Model B |
| Siirt | +0.0047 | Model A |
| Şırnak | -0.0011 | Model B |

Model B achieved lower RMSE in seven provinces.

The largest improvement was observed in Mardin, where RMSE decreased from 0.4671 °C to 0.4550 °C.

Şanlıurfa also demonstrated a notable reduction, from 0.4012 °C to 0.3910 °C.

However, Model A performed slightly better in Gaziantep and Siirt.

These findings indicate that the addition of historical temperature predictors generally improved estimation performance, although the effect varied geographically.

### 5.7. Mean Absolute Error

The lowest MAE values were generally observed in Şırnak and Şanlıurfa.

For Model A, the lowest MAE was recorded in Şırnak at 0.2955 °C.

For Model B, Şırnak also produced the lowest MAE at 0.2954 °C.

Mardin exhibited the highest MAE in both configurations, with 0.3617 °C for Model A and 0.3534 °C for Model B.

The results suggest that estimation errors differ across the provinces, even when the overall model performance is high.

### 5.8. Coefficient of Determination

The coefficient of determination ranged from 0.9979 to 0.9987.

The highest R² value was observed in Şırnak for both models, reaching 0.9987.

The lowest value was 0.9979 in Kilis.

Although these values indicate strong agreement between observed and estimated temperatures, they should be interpreted in the context of the predictor configuration.

In particular, T2M_MAX and T2M_MIN are strongly correlated with T2M and are included as same-day predictors.

Consequently, the high R² values do not independently demonstrate the ability to forecast future daily temperature using information available only before the target day.

### 5.9. Model Bias

The reported bias values were negative across all provinces and both configurations.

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

Under the conventional definition of bias as predicted minus observed temperature, negative values indicate systematic underestimation.

Model B generally reduced the magnitude of the negative bias.

However, bias should be interpreted together with RMSE and MAE because a lower systematic bias does not necessarily imply a lower overall estimation error.

---

## 6. Graphical Results

The following figures summarize the exploratory analysis, feature engineering, temporal validation, model performance, feature importance, and residual diagnostics.

All figures are stored in the repository's root directory.

### 6.1. Exploratory Data Analysis

#### Figure 1. Daily Temperature Distributions

![Daily Temperature Distributions](fig_s4_01_temperature_distributions.png)

#### Figure 2. Monthly Temperature Regime

![Monthly Temperature Regime](fig_s4_02_monthly_temperature_regime.png)

#### Figure 3. Seasonal Temperature Boxplots

![Seasonal Temperature Boxplots](fig_s4_03_seasonal_t2m_boxplots.png)

#### Figure 4. Pearson Correlation Matrix

![Pearson Correlation Matrix](fig_s4_04_correlation_matrix_pearson.png)

### 6.2. Feature Engineering and Historical Temperature Persistence

#### Figure 5. Lag Persistence Correlation

![Lag Persistence Correlation](fig_s5_01_lag_persistence_correlation.png)

#### Figure 6. Lag Alignment in Diyarbakır

![Lag Alignment Diyarbakir](fig_s5_02_lag_alignment_diyarbakir.png)

### 6.3. Temporal Validation

#### Figure 7. Expanding-Window Time-Series Cross-Validation

![Time Series Cross Validation](fig_s6_01_tscv_expanding_windows.png)

#### Figure 8. Training and Testing Temperature Distribution

![Training and Testing Temperature Distribution](fig_s6_02_train_test_t2m_shift.png)

### 6.4. Model Tuning

#### Figure 9. Model RMSE Comparison

![Model RMSE Comparison](fig_s7_01_rmse_comparison.png)

#### Figure 10. Difference in RMSE Between Models

![Model Delta RMSE](fig_s7_03_model_delta_rmse.png)

### 6.5. Model Performance Evaluation

#### Figure 11. RMSE Comparison

![RMSE Comparison](fig_s8_01_rmse_comparison.png)

#### Figure 12. MAE Comparison

![MAE Comparison](fig_s8_02_mae_comparison.png)

#### Figure 13. R² Comparison

![R Squared Comparison](fig_s8_03_r2_comparison.png)

#### Figure 14. Model Performance Difference Heatmap

![Model Performance Difference Heatmap](fig_s8_04_delta_heatmap_modelB_minus_A.png)

### 6.6. Feature Importance

#### Figure 15. Feature Importance Comparison Between Models

![Feature Importance Comparison](fig_s9_01_importance_comparison_AB.png)

#### Figure 16. Model B Feature Importance Heatmap

![Model B Feature Importance Heatmap](fig_s9_02_importance_heatmap_ModelB.png)

### 6.7. Seasonal Model Performance

#### Figure 17. Seasonal RMSE Distribution

![Seasonal RMSE Distribution](fig_s10_01_seasonal_rmse_boxplot.png)

#### Figure 18. Seasonal Performance Difference Heatmap

![Seasonal Performance Difference Heatmap](fig_s10_02_seasonal_delta_heatmap.png)

### 6.8. Residual Diagnostics

#### Figure 19. Residual Distribution

![Residual Distribution](fig_s11_01_residual_distribution.png)

#### Figure 20. Residual Autocorrelation at Lag 1

![Residual Autocorrelation](fig_s11_02_residual_acf_lag1.png)

#### Figure 21. RMSE Under Warm and Cold Temperature Regimes

![Warm and Cold Regime RMSE](fig_s11_03_warm_cold_regime_rmse.png)

#### Figure 22. Observed and Predicted Temperature in 2024

![Observed and Predicted Temperature 2024](fig_s11_04_observed_vs_predicted_2024.png)

---

## 7. Discussion

The results demonstrate that Random Forest regression can achieve high daily mean temperature estimation performance across the nine provinces investigated in Southeastern Türkiye.

The strong correlation between daily mean temperature and maximum and minimum temperature provides an important explanation for the high model performance.

The Pearson coefficients of 0.9915 and 0.9857 indicate that these variables contain substantial information about daily mean temperature.

The lag correlation analysis also demonstrates strong temporal persistence.

The 1-day lag correlations ranged from 0.9856 to 0.9915, while the 7-day lag correlations remained between 0.9189 and 0.9464.

This indicates that historical temperature information may provide additional information for daily temperature estimation.

The comparison between Model A and Model B supports this interpretation.

Model B achieved lower RMSE in seven provinces, particularly in Mardin and Şanlıurfa.

Nevertheless, the improvement was not universal. Model A performed better in Gaziantep and Siirt.

This spatial variation suggests that the contribution of historical temperature predictors may depend on regional meteorological characteristics.

The results also highlight the importance of using chronological validation.

The testing period covers ten years of observations that were not included in the training period.

Furthermore, the training and testing periods showed a positive temperature difference, with testing-period mean temperature increases ranging from 1.13 °C in Şanlıurfa to 1.31 °C in Siirt relative to the training-period means.

This difference is relevant when interpreting model performance under changing thermal conditions.

### 7.1. Interpretation of High Model Performance

The R² values obtained in this study are very high.

However, the presence of same-day maximum and minimum temperature among the predictors means that the modelling task is not equivalent to predicting tomorrow's temperature from historical information alone.

The models estimate daily mean temperature using meteorological information from the same day and, in Model B, additional historical temperature observations.

Therefore, the results should be interpreted as an evaluation of daily temperature estimation rather than a fully independent future-temperature forecasting experiment.

### 7.2. Regional Differences

Mardin exhibited the highest RMSE in both model configurations.

In contrast, Şırnak recorded the lowest RMSE.

These differences indicate that model performance is not identical across the study region.

Potential explanations may include differences in local meteorological variability, temperature distributions, and the relationships between the target and predictor variables.

Further investigation using additional predictors and independent datasets may help clarify these regional differences.

---

## 8. Limitations

Several limitations should be considered when interpreting the findings.

1. The models include contemporaneous maximum and minimum temperature, which are strongly associated with daily mean temperature.

2. The study evaluates daily temperature estimation rather than a strictly future-oriented forecasting framework.

3. The analysis is limited to nine provinces in Southeastern Türkiye.

4. The model configurations are based on Random Forest regression and do not include a comprehensive comparison with all alternative machine learning algorithms.

5. The high R² values should not be interpreted independently of the predictor structure.

6. Although chronological testing was implemented, further evaluation under different climatic conditions and with independent observational datasets would strengthen the assessment of model transferability.

7. The available numerical results do not establish the statistical significance of the differences between Model A and Model B.

8. The seasonal and residual diagnostic figures provide additional visual assessments, but their detailed numerical summaries are not reported here.

---

## 9. Future Research Directions

Future research may extend the present framework through several approaches:

- Testing gradient boosting and other machine learning algorithms.
- Developing strictly day-ahead temperature forecasting models.
- Evaluating models using only predictors available before the target day.
- Investigating extreme temperature estimation.
- Examining the influence of different historical lag structures.
- Comparing model performance across different climatic regions.
- Evaluating model stability under changing climatic conditions.
- Incorporating additional atmospheric and geographical predictors where suitable data are available.

A particularly important next step would be to develop a forecasting framework that excludes same-day maximum and minimum temperature from the predictor set.

Such an approach would provide a more direct evaluation of the ability of machine learning models to estimate future temperature conditions.

---

## 10. Conclusion

This study evaluated Random Forest-based daily mean air temperature estimation across nine provinces in Southeastern Türkiye during 1981–2025.

Two model configurations were developed and evaluated using chronological training and testing periods.

The results demonstrated strong estimation performance, with RMSE values ranging from 0.3860 to 0.4671 °C for Model A and from 0.3849 to 0.4550 °C for Model B.

Model B achieved lower RMSE in seven of the nine provinces, indicating that historical temperature information generally contributed to improved estimation performance.

The largest RMSE reduction was observed in Mardin, followed by Şanlıurfa.

Nevertheless, the results also demonstrated that the contribution of historical temperature information varied across provinces.

The study highlights the importance of exploratory data analysis, feature engineering, leakage auditing, and chronological validation in machine learning applications in climatology.

Overall, the findings provide a regional assessment of Random Forest-based daily temperature estimation and establish a methodological basis for further machine learning research in atmospheric and climate sciences.

---

## 11. Reproducibility and Research Transparency

The analysis was conducted using the R programming environment.

The modelling framework includes:

- Daily meteorological data preparation.
- Exploratory data analysis.
- Correlation analysis.
- Historical temperature lag construction.
- Feature leakage auditing.
- Chronological training and testing.
- Expanding-window time-series cross-validation.
- Random Forest regression using `ranger`.
- Independent test-period evaluation.
- Model performance comparison.
- Graphical diagnostics.

The repository provides the graphical outputs associated with the analysis.

The reported numerical results are based on the Excel result summaries generated during the research workflow.

For reproducibility, the data-processing procedures, model specifications, temporal partitions, and evaluation metrics should be retained alongside the corresponding R scripts and result files.

---

## 12. Author

**Ahmet Solmaz**

Geography | Climatology | Hydroclimatic Research | Environmental Assessment

Research interests include:

- Climate variability and change.
- Temperature variability and extremes.
- Meteorological time-series analysis.
- Machine learning applications in climatology.
- Hydroclimatic research.
- Environmental and regional climate assessment.

---

**Prepared by Ahmet Solmaz**

*Random Forest-Based Daily Temperature Estimation in Southeastern Türkiye (1981–2025).*

