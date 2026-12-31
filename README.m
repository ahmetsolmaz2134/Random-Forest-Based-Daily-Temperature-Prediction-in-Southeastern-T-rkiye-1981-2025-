# Random Forest-Based Daily Temperature Prediction in Southeastern Türkiye (1981–2025)

### A Machine Learning Approach to Daily Mean Air Temperature Estimation Using Meteorological and Temporal Predictors

**Prepared by Ahmet Solmaz**

---

## Abstract

Understanding the temporal variability of daily air temperature is essential for climate research, environmental assessment, agricultural planning, and the evaluation of regional climate characteristics. This study investigates the performance of Random Forest regression models in estimating daily mean air temperature (T2M) across nine provinces in Southeastern Türkiye over the 1981–2025 period.

The research covers Adıyaman, Batman, Diyarbakır, Gaziantep, Kilis, Mardin, Şanlıurfa, Siirt, and Şırnak. Daily meteorological observations were evaluated using an exploratory data analysis framework, followed by feature engineering, temporal validation, and Random Forest modelling implemented through the `ranger` algorithm in R.

Two alternative model configurations were examined. Model A incorporated contemporaneous meteorological variables and deterministic calendar predictors, whereas Model B additionally included historical temperature observations through lagged variables (T2M_LAG1, T2M_LAG3, and T2M_LAG7). The target variable in both configurations was daily mean temperature (T2M).

The dataset contained 16,436 daily observations per province. The temporal validation strategy separated the observations into a training period covering 8 January 1981–31 December 2015 and an independent testing period covering 1 January 2016–31 December 2025. Each provincial test dataset contained 3,653 observations, with no overlap between the training and testing periods.

The results demonstrated consistently high predictive performance. Model B achieved RMSE values ranging from 0.3849 °C in Şırnak to 0.4550 °C in Mardin, while its R² values ranged from 0.9979 to 0.9987. The lowest RMSE was obtained in Şırnak, where Model B achieved an RMSE of 0.3849 °C and an MAE of 0.2954 °C. However, the comparison between the two configurations indicated that the inclusion of lagged temperature predictors did not improve performance uniformly across all provinces.

The findings demonstrate the effectiveness of Random Forest regression in reconstructing daily mean temperature from meteorological and temporal predictors. Nevertheless, the results should be interpreted as daily temperature estimation rather than independent forecasting of future temperatures, because both models incorporate meteorological information from the target day.

**Keywords:** Random Forest, Machine Learning, Daily Temperature, Temperature Estimation, Southeastern Türkiye, Climate Variability, Meteorological Data, Time-Series Validation, `ranger`.

---

## 1. Introduction

Air temperature is one of the fundamental variables used in climatological research. Its temporal variability influences atmospheric processes, hydrological systems, agricultural productivity, ecosystem functioning, and human environmental conditions.

Daily temperature observations provide important information about short-term atmospheric variability and regional climatic characteristics. However, the relationship between daily temperature and other meteorological variables is often nonlinear and spatially heterogeneous.

Traditional statistical approaches can identify linear relationships and temporal tendencies, but they may not fully represent complex interactions among meteorological variables. Machine learning techniques provide alternative modelling frameworks capable of capturing nonlinear relationships and interactions between predictors.

Among these approaches, Random Forest regression is widely used because of its ability to model nonlinear dependencies, accommodate multiple predictors, and reduce the sensitivity of individual decision trees through ensemble learning.

This study applies Random Forest regression to daily mean temperature estimation across nine provinces in Southeastern Türkiye during 1981–2025.

The analysis is structured around four principal stages:

1. Exploratory Data Analysis (EDA).
2. Feature Engineering and Data Leakage Assessment.
3. Temporal Train-Test Separation and Cross-Validation.
4. Random Forest Model Development and Performance Evaluation.

### 1.1. Research Objectives

The principal objectives are:

- To examine the descriptive characteristics of daily meteorological variables across nine provinces.
- To investigate monthly and seasonal temperature variability.
- To evaluate the statistical relationships between temperature, precipitation, relative humidity, and wind speed.
- To construct meteorological and temporal predictors for Random Forest regression.
- To assess the contribution of lagged temperature variables to model performance.
- To establish a temporally independent training and testing framework.
- To compare the predictive performance of two Random Forest configurations.
- To investigate differences in model performance among the nine provinces.

### 1.2. Research Questions

The study addresses the following research questions:

1. How do daily temperature and other meteorological variables differ among the nine provinces?
2. Which meteorological variables exhibit the strongest statistical relationships with daily mean temperature?
3. Does incorporating historical temperature observations improve Random Forest estimation performance?
4. How consistently do the models perform across different provincial climatic conditions?
5. Can a chronological validation framework provide a more realistic assessment of model generalization than random data partitioning?

---

## 2. Study Area

The study covers nine provinces in Southeastern Türkiye:

- Adıyaman
- Batman
- Diyarbakır
- Gaziantep
- Kilis
- Mardin
- Şanlıurfa
- Siirt
- Şırnak

These provinces exhibit substantial differences in elevation, topography, continentality, and regional atmospheric conditions.

The spatial heterogeneity of the study area provides an appropriate framework for evaluating the performance of machine learning models under different climatic conditions.

The inclusion of nine provinces also allows the investigation of whether the predictive performance of Random Forest models remains consistent across different regional temperature regimes.

---

## 3. Data and Variables

### 3.1. Temporal Coverage and Dataset Structure

The study covers the period 1981–2025.

The daily dataset contains:

| Parameter | Description |
|---|---|
| Study period | 1981–2025 |
| Number of provinces | 9 |
| Daily observations per province | 16,436 |
| Total provincial observations | 147,924 |
| Meteorological variables | 5 |
| Target variable | T2M |
| Testing period | 2016–2025 |
| Testing observations per province | 3,653 |
| Model algorithm | Random Forest |
| R implementation | ranger |

The analysis uses daily observations to characterize meteorological variability and construct machine learning predictors.

### 3.2. Meteorological Variables

Six principal variables were included in the exploratory statistical analysis.

| Variable | Description | Unit |
|---|---|---|
| T2M | Daily mean air temperature | °C |
| T2M_MAX | Daily maximum air temperature | °C |
| T2M_MIN | Daily minimum air temperature | °C |
| PRECTOTCORR | Corrected precipitation | mm/day |
| RH2M | Relative humidity at 2 m | % |
| WS10M | Wind speed at 10 m | m/s |

The target variable for both Random Forest configurations was T2M.

### 3.3. Feature Categories

The model predictors were organized into three groups.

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

**Deterministic calendar predictors**

- MONTH
- DOY

The meteorological predictors represent conditions observed on the target day, while lagged variables represent historical temperature information.

---

## 4. Methodology

### 4.1. Exploratory Data Analysis

Exploratory Data Analysis was performed to characterize the distribution, variability, and relationships of the meteorological variables.

The descriptive analysis included:

- Mean, minimum, and maximum values.
- Standard deviation and coefficient of variation.
- Monthly temperature characteristics.
- Seasonal temperature characteristics.
- Pearson correlation analysis.
- Spearman rank correlation analysis.
- Province-specific correlation matrices.

The analysis was used to identify regional differences and evaluate the statistical structure of the input variables before model development.

### 4.2. Pearson Correlation

Pearson's correlation coefficient was used to evaluate linear associations between meteorological variables.

The coefficient is expressed as:

\[
r_{xy} =
\frac{\operatorname{Cov}(X,Y)}
{\sigma_X \sigma_Y}
\]

Values approaching +1 indicate strong positive linear relationships, whereas values approaching -1 indicate strong negative relationships.

### 4.3. Spearman Rank Correlation

Spearman's rank correlation coefficient was employed to evaluate monotonic relationships without requiring a strictly linear association.

The comparison between Pearson and Spearman coefficients provides additional information about the statistical relationships among meteorological variables.

### 4.4. Feature Engineering

Historical temperature predictors were generated using daily lag structures.

The lag variables were defined as:

\[
T2M_{t-1}, \quad T2M_{t-3}, \quad T2M_{t-7}
\]

These variables represent temperature observations from one, three, and seven days before the target observation.

The use of historical temperature information allows the model to incorporate short-term thermal persistence.

Missing observations generated by lag construction were excluded from model-ready datasets.

### 4.5. Data Leakage Assessment

A leakage audit was conducted to verify the temporal structure and availability of lagged predictors.

The audit produced the following results:

| Audit parameter | Result |
|---|---:|
| Total observations per province | 16,436 |
| Non-unit temporal steps | 0 |
| Missing T2M_LAG1 values | 1 |
| Missing T2M_LAG3 values | 3 |
| Missing T2M_LAG7 values | 7 |
| Model A training-ready observations | 12,783 |
| Model B training-ready observations | 12,776 |
| Test observations per model | 3,653 |

The absence of non-unit temporal steps indicates that the daily observation sequence was continuous within the evaluated datasets.

The lagged predictors were constructed exclusively from previous temperature observations. No future temperature values were intentionally incorporated into the lag features.

However, the use of contemporaneous meteorological variables means that the models should be interpreted as temperature estimation systems rather than operational forecasts based exclusively on information available before the target day.

### 4.6. Random Forest Regression

Random Forest is an ensemble learning algorithm that combines multiple decision trees to generate a regression estimate.

The model can be represented as:

\[
\hat{f}(x)=
\frac{1}{B}
\sum_{b=1}^{B}T_b(x)
\]

where:

- \(B\) represents the number of trees.
- \(T_b(x)\) represents the prediction of the \(b\)-th decision tree.
- \(\hat{f}(x)\) represents the final ensemble estimate.

Random Forest can capture nonlinear relationships between meteorological predictors and the target temperature variable.

The implementation used the `ranger` package in R.

### 4.7. Model Configurations

Two alternative predictor configurations were developed.

**Model A: Meteorological and Calendar Predictors**

Model A used:

- T2M_MAX
- T2M_MIN
- RH2M
- PRECTOTCORR
- WS10M
- MONTH
- DOY

**Model B: Meteorological, Calendar, and Lagged Temperature Predictors**

Model B incorporated the same predictor groups as Model A, with the addition of:

- T2M_LAG1
- T2M_LAG3
- T2M_LAG7

This comparison was designed to examine whether historical thermal information provides additional explanatory value beyond contemporaneous meteorological and calendar variables.

### 4.8. Hyperparameter Configuration

The final Random Forest configurations used the following parameters:

| Parameter | Model A | Model B |
|---|---:|---:|
| Algorithm | ranger | ranger |
| Number of trees | 250 | 250 |
| Minimum node size | 5 | 5 |
| mtry | 4 | 6 |

Three candidate `mtry` values were evaluated for each province-model combination.

The selected values generally corresponded to the lowest cross-validation RMSE.

For example, the selected Model B configuration for Adıyaman achieved a mean cross-validation RMSE of 0.4169, while the selected Model A configuration for Şırnak achieved 0.3891.

### 4.9. Temporal Train-Test Separation

A chronological separation strategy was employed to preserve the temporal ordering of observations.

| Dataset | Start date | End date | Observations |
|---|---|---|---:|
| Training | 1981-01-08 | 2015-12-31 | 12,776 |
| Testing | 2016-01-01 | 2025-12-31 | 3,653 |

The separation was performed without random shuffling.

The overlap between the training and testing periods was zero days.

This design ensures that model evaluation is conducted using observations from a later period than the principal training dataset.

### 4.10. Time-Series Cross-Validation

Four expanding-window cross-validation folds were used.

| Fold | Training period | Validation period | Training observations | Validation observations |
|---|---|---|---:|---:|
| Fold 1 | 1981–2002 | 2003–2005 | 8,028 | 1,096 |
| Fold 2 | 1981–2005 | 2006–2008 | 9,124 | 1,096 |
| Fold 3 | 1981–2008 | 2009–2011 | 10,220 | 1,095 |
| Fold 4 | 1981–2011 | 2012–2015 | 11,315 | 1,461 |

The expanding-window structure preserves chronological order and progressively increases the training sample.

This approach is more appropriate for temporal datasets than conventional random cross-validation when the objective is to evaluate model performance under changing temporal conditions.

### 4.11. Model Evaluation Metrics

Model performance was assessed using RMSE, MAE, coefficient of determination, and bias.

**Root Mean Square Error (RMSE)**

\[
RMSE =
\sqrt{
\frac{1}{n}
\sum_{i=1}^{n}
(y_i-\hat{y}_i)^2
}
\]

**Mean Absolute Error (MAE)**

\[
MAE =
\frac{1}{n}
\sum_{i=1}^{n}
|y_i-\hat{y}_i|
\]

**Coefficient of Determination (R²)**

\[
R^2 =
1-
\frac{\sum_{i=1}^{n}(y_i-\hat{y}_i)^2}
{\sum_{i=1}^{n}(y_i-\bar{y})^2}
\]

**Mean Bias Error (Bias)**

\[
Bias =
\frac{1}{n}
\sum_{i=1}^{n}
(\hat{y}_i-y_i)
\]

Lower RMSE and MAE values indicate smaller estimation errors. Higher R² values indicate a greater proportion of observed variability explained by the model.

Negative bias values indicate systematic underestimation under the definition adopted in this study.

---

## 5. Results

### 5.1. Descriptive Characteristics of Daily Temperature

The exploratory analysis identified considerable differences in daily mean temperature among the nine provinces.

Şanlıurfa recorded the highest mean T2M value at 17.58 °C, followed by Kilis at 17.03 °C.

Adıyaman exhibited the lowest reported mean temperature at 10.84 °C. The remaining provinces generally recorded mean temperatures between 14.67 °C and 15.94 °C.

These results indicate that the regional temperature structure is not spatially uniform.

The differences among provinces provide an important context for evaluating the generalization capacity of the Random Forest models.

### 5.2. Daily Temperature Extremes

The maximum and minimum temperature statistics revealed substantial differences in the observed thermal extremes.

| Province | Temperature characteristic | Value |
|---|---|---:|
| Kilis | Highest T2M_MAX | 48.45 °C |
| Şanlıurfa | T2M_MAX | 48.01 °C |
| Siirt | Lowest T2M_MIN | -23.15 °C |
| Mardin | T2M_MIN | -22.04 °C |
| Diyarbakır | T2M_MIN | -21.69 °C |

Kilis recorded the highest daily maximum temperature at 48.45 °C, while Siirt recorded the lowest daily minimum temperature at -23.15 °C.

The coexistence of high summer maxima and low winter minima demonstrates the substantial seasonal thermal variability within the study region.

### 5.3. Precipitation Characteristics

Daily precipitation exhibited a highly skewed distribution.

The median PRECTOTCORR value was 0.00 mm across all nine provinces.

Mean daily precipitation ranged from:

- 0.94 mm in Şanlıurfa.
- 1.33 mm in Batman.

The highest reported daily precipitation values were:

| Province | Maximum daily precipitation |
|---|---:|
| Kilis | 139.86 mm |
| Siirt | 103.78 mm |

The difference between the zero median and positive mean values indicates the influence of intermittent precipitation events.

The particularly high maximum values in Kilis and Siirt demonstrate that occasional intense precipitation events can contribute substantially to the distribution of daily precipitation.

### 5.4. Relative Humidity and Wind Speed

Relative humidity and wind speed also exhibited considerable spatial differences.

| Variable | Province | Mean value |
|---|---|---:|
| RH2M | Şırnak | 47.90% |
| RH2M | Kilis | 61.92% |
| WS10M | Batman | 2.28 m/s |
| WS10M | Gaziantep | 4.08 m/s |

Kilis recorded the highest mean relative humidity, whereas Şırnak exhibited the lowest.

Gaziantep recorded the highest mean wind speed at 4.08 m/s, compared with 2.28 m/s in Batman.

These differences highlight the importance of considering multiple meteorological variables in regional temperature estimation.

### 5.5. Monthly and Seasonal Temperature Variability

Monthly and seasonal analyses revealed distinct thermal regimes across the study area.

The mean summer temperatures ranged from 22.83 °C in Adıyaman to 30.18 °C in Şanlıurfa.

Winter temperatures showed a different spatial structure.

Most provinces exhibited winter mean temperatures between 5.08 °C and 6.11 °C. However, Adıyaman recorded a notably negative winter mean of -1.12 °C.

The seasonal maximum and minimum temperatures in Adıyaman were:

| Variable | Winter mean |
|---|---:|
| T2M | -1.12 °C |
| T2M_MAX | 3.40 °C |
| T2M_MIN | -4.72 °C |

The difference between Adıyaman and the other provinces emphasizes the importance of provincial-scale analysis rather than relying exclusively on regional averages.

### 5.6. Correlation Analysis

Pearson and Spearman correlation analyses demonstrated strong associations between temperature variables.

The regional correlation results are summarized below.

| Variable relationship | Pearson r | Spearman ρ |
|---|---:|---:|
| T2M – T2M_MAX | 0.9915 | 0.9913 |
| T2M – T2M_MIN | 0.9857 | 0.9856 |
| T2M – RH2M | -0.8041 | -0.8009 |
| RH2M – PRECTOTCORR | 0.4202 | 0.6298 |

T2M exhibited an exceptionally strong positive association with both maximum and minimum temperature.

The correlation between T2M and T2M_MAX was 0.9915 according to Pearson's coefficient, while the corresponding Spearman coefficient was 0.9913.

Similarly, the relationship between T2M and T2M_MIN reached 0.9857 and 0.9856, respectively.

A strong negative association was observed between T2M and RH2M.

The Pearson coefficient was -0.8041, while the Spearman coefficient was -0.8009.

The RH2M–PRECTOTCORR relationship demonstrated a larger difference between the two correlation methods. Pearson's coefficient was 0.4202, compared with a Spearman coefficient of 0.6298.

This difference suggests that the monotonic association between humidity and precipitation is stronger than the corresponding linear association.

Province-specific correlations also revealed regional differences. For example, Adıyaman exhibited a T2M–RH2M Pearson correlation of -0.8318.

These findings indicate that meteorological relationships should be evaluated at both regional and provincial scales.

---

## 6. Feature Engineering and Temporal Integrity

### 6.1. Lagged Temperature Correlations

Daily temperature exhibited very strong temporal persistence across all nine provinces.

| Lag variable | Correlation range |
|---|---:|
| T2M_LAG1 | 0.9856–0.9915 |
| T2M_LAG3 | 0.9503–0.9702 |
| T2M_LAG7 | 0.9189–0.9464 |

The strongest lagged association was observed at the one-day lag.

The correlation decreased as the temporal distance increased from one to seven days.

This pattern is consistent with the short-term persistence of atmospheric temperature conditions.

The results provide a statistical justification for including lagged temperature variables in Model B.

### 6.2. Leakage Audit

The leakage audit confirmed that the daily datasets contained no non-unit temporal steps.

The expected missing lag observations were:

- One missing observation for T2M_LAG1.
- Three missing observations for T2M_LAG3.
- Seven missing observations for T2M_LAG7.

The audit also confirmed that both model configurations retained 3,653 test observations per province.

The first test observation was dated 1 January 2016.

These checks support the consistency of the temporal feature construction and chronological evaluation framework.

### 6.3. Interpretation of Predictor Availability

The study distinguishes between historical and contemporaneous predictors.

Lagged temperature variables are derived from observations preceding the target date and therefore represent historical information.

However, T2M_MAX, T2M_MIN, RH2M, PRECTOTCORR, and WS10M are same-day predictors.

Consequently, the current model framework estimates daily mean temperature using information from the same day and historical temperature persistence.

It should not be interpreted as a strict day-ahead forecasting system.

A future forecasting-oriented extension would need to restrict predictors to information available before the target date.

---

## 7. Random Forest Model Performance

### 7.1. Overall Comparison of Model A and Model B

The independent testing period was used to compare the two Random Forest configurations.

The following table presents the provincial results.

| Province | RMSE A | RMSE B | ΔRMSE (B−A) | MAE A | MAE B | R² A | R² B | Bias A | Bias B |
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

*RMSE, MAE, and Bias are expressed in °C. ΔRMSE represents Model B minus Model A. Negative values indicate lower RMSE for Model B.*

### 7.2. RMSE Evaluation

Model B achieved lower RMSE values in seven of the nine provinces.

The largest improvement was recorded in Mardin:

- Model A RMSE: 0.4671 °C.
- Model B RMSE: 0.4550 °C.
- Improvement: 0.0121 °C.

Şanlıurfa also demonstrated a notable improvement:

- Model A RMSE: 0.4012 °C.
- Model B RMSE: 0.3910 °C.
- Improvement: 0.0102 °C.

Adıyaman and Diyarbakır also showed reductions in RMSE.

However, Model B did not improve RMSE in every province.

In Gaziantep, RMSE increased from 0.4196 °C to 0.4209 °C.

In Siirt, RMSE increased from 0.4107 °C to 0.4154 °C.

These results demonstrate that adding lagged temperature predictors does not necessarily produce a uniform improvement across different climatic environments.

### 7.3. MAE Evaluation

The MAE results provide additional information about average absolute estimation errors.

The lowest Model B MAE was recorded in Şırnak at 0.2954 °C.

Şanlıurfa followed with 0.3006 °C.

Mardin recorded the highest Model B MAE at 0.3534 °C.

Model B reduced MAE in Batman, Diyarbakır, Mardin, and Şanlıurfa, while increases were observed in Adıyaman, Gaziantep, Kilis, and Siirt.

The differences between RMSE and MAE patterns indicate that the two metrics capture different aspects of model error distribution.

### 7.4. Coefficient of Determination

The R² values ranged from 0.9979 to 0.9987 across the provincial models.

Şırnak achieved the highest reported R² value of 0.9987.

Batman, Şanlıurfa, and Siirt also exhibited high R² values.

These results indicate that the models explained a very large proportion of the observed daily mean temperature variability during the testing period.

Nevertheless, the high R² values should be interpreted in the context of the predictor structure.

The inclusion of contemporaneous maximum and minimum temperature variables provides highly informative information about the target variable.

Therefore, the results do not independently demonstrate the ability to forecast future temperature using only previously available information.

### 7.5. Bias Evaluation

All reported bias values were negative, indicating systematic underestimation under the adopted definition.

Model B reduced the magnitude of negative bias in all nine provinces.

For example:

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

The improvement in bias magnitude indicates that the inclusion of lagged temperature predictors reduced systematic underestimation across the evaluated provinces.

This improvement is particularly relevant because RMSE and MAE do not independently describe the direction of systematic model error.

---

## 8. Provincial Model Assessment

### 8.1. Adıyaman

Adıyaman recorded an RMSE reduction from 0.4482 °C in Model A to 0.4408 °C in Model B.

The corresponding bias improved from -0.1058 °C to -0.0742 °C.

The province also exhibited a distinctive seasonal temperature structure, including a winter mean T2M value of -1.12 °C.

The results suggest that historical temperature predictors provide additional information for daily temperature estimation in Adıyaman.

### 8.2. Batman

Batman demonstrated relatively strong model performance.

Model B achieved an RMSE of 0.4193 °C and an MAE of 0.3270 °C.

The one-day lag correlation was within the overall high regional range, and the province recorded the lowest mean wind speed at 2.28 m/s.

The addition of historical temperature predictors produced modest improvements in both RMSE and MAE.

### 8.3. Diyarbakır

Diyarbakır achieved an RMSE of 0.4259 °C under Model B, compared with 0.4330 °C under Model A.

Its Model B MAE was 0.3301 °C.

The strong negative relationship between T2M and relative humidity observed in the provincial analysis of Adıyaman was also representative of the broader regional humidity-temperature structure.

The results demonstrate the usefulness of incorporating historical thermal information in the Diyarbakır model.

### 8.4. Gaziantep

Gaziantep exhibited an increase in RMSE from 0.4196 °C to 0.4209 °C after the inclusion of lagged temperature predictors.

The MAE also increased from 0.3203 °C to 0.3260 °C.

However, the magnitude of negative bias decreased substantially, from -0.0535 °C to -0.0205 °C.

This indicates that the second configuration improved systematic bias while producing slightly larger RMSE and MAE values.

### 8.5. Kilis

Kilis recorded the highest daily maximum temperature in the study, reaching 48.45 °C.

Its mean relative humidity was also the highest among the provinces at 61.92%.

Model B achieved an RMSE of 0.4114 °C, compared with 0.4122 °C in Model A.

Although the RMSE improvement was small, the bias magnitude decreased from 0.0409 °C to 0.0113 °C.

### 8.6. Mardin

Mardin recorded the highest Model A and Model B RMSE values among the nine provinces.

However, the addition of lagged temperature predictors produced the largest RMSE reduction.

RMSE decreased from 0.4671 °C to 0.4550 °C.

MAE decreased from 0.3617 °C to 0.3534 °C.

These results indicate that historical temperature information was particularly beneficial for the Mardin configuration.

### 8.7. Şanlıurfa

Şanlıurfa recorded the highest mean daily temperature at 17.58 °C and the highest mean summer temperature at 30.18 °C.

The province achieved an RMSE of 0.3910 °C and an MAE of 0.3006 °C under Model B.

The reduction in RMSE relative to Model A was 0.0102 °C.

The results indicate that the lagged temperature variables contributed to improved temperature estimation in Şanlıurfa.

### 8.8. Siirt

Siirt recorded the lowest daily minimum temperature at -23.15 °C.

The Model B RMSE increased from 0.4107 °C to 0.4154 °C.

However, the magnitude of negative bias decreased from 0.0772 °C to 0.0462 °C.

This demonstrates that improvements in systematic bias do not necessarily correspond to reductions in total squared prediction error.

### 8.9. Şırnak

Şırnak achieved the best overall Model B performance according to RMSE and MAE.

The model recorded:

- RMSE: 0.3849 °C.
- MAE: 0.2954 °C.
- R²: 0.9987.
- Bias: -0.0426 °C.

The province also recorded the lowest mean relative humidity at 47.90%.

The combination of low RMSE, low MAE, and high R² indicates strong model performance during the independent testing period.

---

## 9. Discussion

The results demonstrate that Random Forest regression can represent the complex statistical relationships between daily mean temperature and meteorological predictors across the nine provinces.

The exceptionally strong correlations between T2M and both T2M_MAX and T2M_MIN indicate that contemporaneous thermal variables contain substantial information about daily mean temperature.

The strong negative association between temperature and relative humidity further demonstrates the importance of atmospheric moisture conditions in regional temperature variability.

The lagged correlation analysis revealed considerable temporal persistence in daily temperature.

The one-day lag correlation ranged from 0.9856 to 0.9915, while the seven-day lag correlation remained between 0.9189 and 0.9464.

This persistence provides a statistical explanation for the potential usefulness of historical temperature predictors.

Nevertheless, the comparison of Model A and Model B demonstrates that the contribution of lagged variables is not spatially uniform.

Model B reduced RMSE in seven provinces, while small increases were observed in Gaziantep and Siirt.

The most pronounced improvement was recorded in Mardin.

The findings also show that bias reduction and overall error reduction are not identical objectives.

Although Model B reduced the magnitude of negative bias in every province, it did not reduce both RMSE and MAE universally.

This distinction is important when evaluating machine learning models for climatological applications.

The chronological train-test structure provides a further methodological advantage.

By using 1981–2015 for training and 2016–2025 for testing, the evaluation framework examines model performance on a later period that was not used for the principal model fitting.

However, the high R² values should not be interpreted as evidence of operational future forecasting capability because contemporaneous meteorological variables are included in the predictor set.

A more demanding forecasting experiment would require a separate predictor design based exclusively on information available before the target day.

---

## 10. Scientific Contributions

The main contributions of this study can be summarized as follows:

1. A multi-provincial Random Forest framework was developed for daily mean temperature estimation across nine provinces in Southeastern Türkiye.

2. A 1981–2025 daily dataset was evaluated using a structured exploratory analysis framework.

3. The relationships among daily temperature, maximum and minimum temperature, precipitation, relative humidity, and wind speed were investigated.

4. Historical temperature predictors were constructed using one-day, three-day, and seven-day lags.

5. A leakage audit was implemented to assess temporal continuity and lag construction.

6. Chronological training and testing periods were established without temporal overlap.

7. An expanding-window time-series cross-validation framework was used for model evaluation and parameter selection.

8. Two alternative Random Forest configurations were compared using independent testing data.

9. Provincial differences in RMSE, MAE, R², and bias were examined.

10. The limitations associated with contemporaneous predictor availability were explicitly considered.

---

## 11. Limitations

Several limitations should be considered when interpreting the results.

First, the models use same-day meteorological predictors, including T2M_MAX and T2M_MIN. Therefore, the experiment represents daily temperature estimation rather than strict future-day forecasting.

Second, the high R² values are partly associated with the strong statistical relationship between the target variable and the contemporaneous maximum and minimum temperature predictors.

Third, the study evaluates nine provinces in Southeastern Türkiye. The findings should not automatically be generalized to other geographical regions without additional validation.

Fourth, Random Forest performance may vary under different predictor configurations, hyperparameter settings, and temporal conditions.

Fifth, the current analysis focuses on model estimation accuracy. It does not independently establish causal relationships between meteorological variables and temperature.

Finally, the differences between the two model configurations should be interpreted in relation to the selected performance metrics rather than assuming that the addition of lagged predictors will always improve estimation.

---

## 12. Future Research Directions

Future extensions may investigate:

- Strict day-ahead temperature forecasting using only previously available meteorological information.
- Comparison of Random Forest with XGBoost, Support Vector Regression, and other machine learning algorithms.
- Seasonal and extreme-temperature-specific model performance.
- Feature importance and permutation-based predictor evaluation.
- SHAP-based interpretation of nonlinear predictor contributions.
- Evaluation of model stability under different climatic periods.
- Independent testing across additional geographical regions.
- Probabilistic temperature estimation and prediction intervals.

These extensions could provide a more comprehensive understanding of the applicability of machine learning methods to regional climatological research.

---

## 13. Conclusion

This study evaluated Random Forest regression for daily mean temperature estimation across nine provinces in Southeastern Türkiye during 1981–2025.

The analysis combined exploratory data analysis, feature engineering, temporal integrity assessment, time-series cross-validation, and independent testing.

The results demonstrated strong model performance, with Model B achieving RMSE values between 0.3849 °C and 0.4550 °C and R² values between 0.9979 and 0.9987.

Şırnak achieved the lowest RMSE and MAE, while Mardin exhibited the largest improvement in RMSE following the inclusion of lagged temperature predictors.

The comparison showed that historical temperature information improved RMSE in seven of the nine provinces. However, the improvements were not uniform, highlighting the importance of provincial-scale model assessment.

Model B also reduced the magnitude of negative bias in all nine provinces.

Overall, the findings demonstrate the potential of Random Forest regression for estimating daily mean temperature from meteorological and temporal predictors.

The study also emphasizes the importance of chronological validation, explicit leakage assessment, and careful interpretation of model performance in climatological machine learning applications.

---

## 14. Repository Structure

The project is organized into four principal analytical stages.

```text
Random-Forest-Based-Daily-Temperature-Prediction/
│
├── README.md
│
├── Stage4_EDA_Results.xlsx
│
├── Stage5_Features_Results.xlsx
│
├── Stage6_Split_Audit.xlsx
│
├── Stage7_RF_Turbo_Results.xlsx
│
├── graphs/
│   ├── EDA visualizations
│   ├── Feature engineering visualizations
│   ├── Temporal validation visualizations
│   └── Random Forest performance visualizations
│
└── scripts/
    ├── Exploratory data analysis
    ├── Feature engineering
    ├── Temporal validation
    └── Random Forest modelling
```

*The directory structure above describes the intended organization of the research materials. File names should be adjusted to match the actual repository contents.*

---

## 15. Reproducibility and Computational Environment

The analysis was developed using the R programming environment.

The principal modelling algorithm was implemented through the `ranger` package.

The analytical workflow consists of:

1. Data preparation and quality assessment.
2. Exploratory statistical analysis.
3. Feature engineering.
4. Temporal integrity and leakage assessment.
5. Chronological train-test separation.
6. Expanding-window cross-validation.
7. Random Forest parameter selection.
8. Independent testing and model comparison.
9. Statistical interpretation and visualization.

The use of structured intermediate result files allows the analytical stages to be evaluated separately and supports transparent reporting of the model results.

---

## 16. Author

**Ahmet Solmaz**

Geography | Climatology | Hydroclimatic Research | Machine Learning

Research interests include:

- Climate variability and change.
- Statistical climatology.
- Meteorological time-series analysis.
- Machine learning applications in climatology.
- Temperature and precipitation extremes.
- Regional climate assessment.

**Prepared by Ahmet Solmaz**

---

## 17. Research Statement

This repository presents a regional machine learning investigation of daily temperature variability in Southeastern Türkiye.

The study emphasizes transparent model evaluation, temporal validation, provincial comparisons, and scientifically cautious interpretation of predictive performance.

All numerical results reported in this README are based on the summarized outputs of the four analytical stages of the project.

**Research period:** 1981–2025  
**Geographical coverage:** Nine provinces in Southeastern Türkiye  
**Target variable:** Daily mean air temperature (T2M)  
**Primary algorithm:** Random Forest Regression (`ranger`)  
**Model evaluation:** RMSE, MAE, R², and Bias

**Prepared by Ahmet Solmaz**
