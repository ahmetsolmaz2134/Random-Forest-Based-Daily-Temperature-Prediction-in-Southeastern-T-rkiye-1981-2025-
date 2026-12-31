# Random Forest-Based Daily Temperature Prediction in Southeastern Türkiye (1981–2025)

### A Machine Learning Approach to Meteorological Temperature Prediction Using NASA POWER Data

**Author:** Ahmet Solmaz  
**Study Period:** 1981–2025  
**Study Area:** Southeastern Anatolia Region, Türkiye  
**Spatial Coverage:** 9 Provinces  
**Data Source:** NASA POWER  
**Programming Language:** R  
**Machine Learning Algorithm:** Random Forest Regression

---

## 1. Abstract

Understanding daily temperature variability is essential for assessing regional climate characteristics and improving meteorological prediction capabilities. Machine learning algorithms provide an alternative approach to conventional statistical methods by identifying complex relationships between meteorological variables.

This study aims to develop and evaluate Random Forest regression models for predicting daily mean air temperature across nine provinces in Southeastern Türkiye during the period 1981–2025.

Daily meteorological observations obtained from the NASA Prediction of Worldwide Energy Resources (POWER) database will be used to construct a regional dataset. The analysis will incorporate meteorological variables, including mean air temperature, maximum and minimum temperature, relative humidity, precipitation, and wind speed.

Two Random Forest model configurations will be developed. The first model will use meteorological predictors, whereas the second model will additionally incorporate antecedent temperature information through lagged variables. This comparison will help assess the contribution of historical temperature information to prediction performance.

Model performance will be evaluated using Root Mean Square Error (RMSE), Mean Absolute Error (MAE), and the coefficient of determination (R²). Variable importance, seasonal prediction performance, and residual characteristics will also be examined.

The research is designed to provide a reproducible machine learning framework for investigating daily temperature prediction performance across different climatic settings in Southeastern Türkiye.

---

## 2. Study Area

The study focuses on nine provinces representing the Southeastern Anatolia Region of Türkiye:

1. Adıyaman
2. Batman
3. Diyarbakır
4. Gaziantep
5. Kilis
6. Mardin
7. Siirt
8. Şanlıurfa
9. Şırnak

These provinces exhibit differences in elevation, continentality, topographic characteristics, and regional meteorological conditions.

The inclusion of all nine provinces enables a comparative assessment of Random Forest prediction performance across different local climatic environments.

---

## 3. Research Objectives

The primary objectives are:

- To develop Random Forest regression models for daily mean temperature prediction.
- To evaluate the predictive performance of meteorological variables.
- To investigate the contribution of antecedent temperature conditions.
- To compare model performance across nine provinces.
- To identify the most influential meteorological predictors.
- To evaluate seasonal differences in prediction accuracy.
- To examine the temporal characteristics of model residuals.
- To establish a reproducible R-based machine learning workflow.

---

## 4. Research Questions

The study addresses the following research questions:

1. How accurately can Random Forest predict daily mean temperature across Southeastern Türkiye?
2. Does incorporating antecedent temperature information improve prediction performance?
3. Which meteorological predictors contribute most strongly to model predictions?
4. Does prediction accuracy differ among the nine provinces?
5. Are there seasonal differences in Random Forest performance?
6. Does the model perform differently under relatively warm and cold conditions?

---

## 5. Data Sources and Variables

### 5.1. NASA POWER

Daily meteorological data will be obtained from the NASA POWER database.

**Data access:** https://power.larc.nasa.gov/

**Temporal coverage:** 1 January 1981 – 31 December 2025.

### 5.2. Meteorological Variables

| Variable | Description | Unit |
|---|---|---|
| T2M | Daily mean air temperature | °C |
| T2M_MAX | Daily maximum air temperature | °C |
| T2M_MIN | Daily minimum air temperature | °C |
| RH2M | Relative humidity at 2 m | % |
| PRECTOTCORR | Corrected precipitation | mm/day |
| WS10M | Wind speed at 10 m | m/s |

**Target variable:** T2M (Daily Mean Air Temperature).

**Predictor variables:** Meteorological variables and appropriately constructed antecedent temperature features.

The final predictor set will be determined according to the prediction design and the availability of information at the prediction time.

---

## 6. Methodology

The methodological framework consists of the following stages.

### 6.1. Data Acquisition and Preprocessing

Daily meteorological records will be retrieved from NASA POWER for all nine provinces.

The preprocessing procedure will include:

- Data retrieval and integration.
- Date and variable consistency checks.
- Missing-value identification.
- Duplicate record detection.
- Physical plausibility checks.
- Preparation of province-specific datasets.
- Construction of the final modelling dataset.

### 6.2. Exploratory Data Analysis

Exploratory analysis will be conducted to investigate the statistical and temporal characteristics of the meteorological variables.

The following indicators will be examined:

- Mean and median.
- Standard deviation.
- Minimum and maximum.
- Interquartile range.
- Seasonal distributions.
- Correlation structure.

### 6.3. Feature Engineering

Antecedent temperature variables will be constructed to represent historical temperature conditions.

The proposed lagged predictors include:

- T2M at lag 1 day.
- T2M at lag 3 days.
- T2M at lag 7 days.

Calendar-based variables, including month and day of year, may also be incorporated to represent seasonal temperature variability.

All lagged variables will be calculated separately for each province to prevent information transfer between locations.

### 6.4. Random Forest Regression

Random Forest is an ensemble machine learning algorithm that combines multiple decision trees to produce predictions.

The algorithm will be implemented using the `randomForest` package in R.

Two model configurations will be evaluated:

**Model A – Meteorological Predictors**

This model will use meteorological variables to estimate daily mean temperature.

**Model B – Meteorological and Antecedent Temperature Predictors**

This model will incorporate meteorological variables together with lagged temperature information.

The comparison will determine whether antecedent temperature conditions improve predictive performance.

### 6.5. Training and Testing Strategy

The temporal structure of the dataset will be preserved during model evaluation.

| Dataset | Period | Purpose |
|---|---|---|
| Training | 1981–2015 | Model development |
| Testing | 2016–2025 | Independent temporal evaluation |

Random shuffling of observations between training and testing datasets will not be applied.

Hyperparameter optimization will be conducted using time-ordered validation within the training period.

### 6.6. Model Evaluation Metrics

Model performance will be assessed using three principal metrics.

**Root Mean Square Error (RMSE)**

Measures the magnitude of prediction errors and gives greater weight to larger errors.

**Mean Absolute Error (MAE)**

Represents the average absolute difference between observed and predicted temperatures.

**Coefficient of Determination (R²)**

Evaluates the proportion of observed temperature variability explained by the model.

The three indicators will be calculated separately for each province and model configuration.

---

## 7. Variable Importance Analysis

Random Forest variable importance will be examined to identify predictors that contribute most strongly to model predictions.

The analysis will focus on:

- Meteorological predictor importance.
- Antecedent temperature contributions.
- Differences in predictor importance among provinces.
- Seasonal changes in predictor importance.

Variable importance will be interpreted as a measure of predictive contribution rather than causal influence.

---

## 8. Seasonal Model Performance

Prediction accuracy will be assessed separately for four meteorological seasons:

| Season | Months |
|---|---|
| Winter | December–February |
| Spring | March–May |
| Summer | June–August |
| Autumn | September–November |

Seasonal RMSE, MAE, and R² values will be calculated for each province.

This analysis will help identify potential differences in model performance under contrasting seasonal meteorological conditions.

---

## 9. Model Diagnostics

Residual analysis will be conducted to assess the characteristics of prediction errors.

The diagnostic framework will include:

- Observed versus predicted temperature comparisons.
- Residual distribution analysis.
- Residual time-series plots.
- Residual autocorrelation.
- Error patterns across temperature ranges.
- Seasonal residual comparisons.

These analyses will provide additional information about the strengths and limitations of the Random Forest models.

---

## 10. Expected Figures and Visualizations

The following scientific figures will be generated during the analysis.

| Figure | Description |
|---|---|
| Figure 1 | Study period and dataset coverage |
| Figure 2 | Daily temperature distributions across provinces |
| Figure 3 | Observed and predicted temperature time series |
| Figure 4 | Observed versus predicted temperature scatterplots |
| Figure 5 | Random Forest variable importance |
| Figure 6 | RMSE comparison among provinces |
| Figure 7 | MAE comparison among provinces |
| Figure 8 | R² comparison among provinces |
| Figure 9 | Seasonal prediction performance |
| Figure 10 | Residual distribution |
| Figure 11 | Residual autocorrelation |
| Figure 12 | Model A versus Model B performance |

All figures will be exported in high-resolution PNG format for scientific documentation and GitHub presentation.

---

## 11. Expected Scientific Contributions

This research is expected to contribute to the application of machine learning in regional climatology through:

1. A province-level evaluation of daily temperature prediction.
2. A comparison of meteorological and antecedent temperature predictors.
3. An assessment of seasonal differences in prediction performance.
4. An investigation of spatial differences in model accuracy.
5. A reproducible machine learning workflow developed entirely in R.

The study will also demonstrate the applicability and limitations of Random Forest regression for meteorological prediction using gridded climate data.

---

## 12. Software and R Packages

The analysis will be conducted entirely in R.

| Package | Main Function |
|---|---|
| `nasapower` | NASA POWER data retrieval |
| `dplyr` | Data manipulation |
| `tidyr` | Data organization |
| `lubridate` | Date processing |
| `ggplot2` | Scientific visualization |
| `randomForest` | Random Forest modelling |
| `Metrics` | Prediction evaluation |
| `corrplot` | Correlation visualization |
| `patchwork` | Combining scientific figures |
| `readr` | Data import and export |
| `openxlsx` | Excel output |

---

## 13. Repository Structure

```text
Random-Forest-Daily-Temperature-Prediction-Southeastern-Turkiye/
│
├── README.md
│
├── data/
│   ├── raw/
│   └── processed/
│
├── excel/
│   ├── meteorological_dataset.xlsx
│   ├── model_performance.xlsx
│   └── variable_importance.xlsx
│
├── graphs/
│   ├── temperature_distributions.png
│   ├── observed_vs_predicted.png
│   ├── variable_importance.png
│   ├── seasonal_performance.png
│   ├── model_comparison.png
│   └── residual_analysis.png
│
├── results/
│   ├── model_results.csv
│   ├── prediction_results.csv
│   └── residual_results.csv
│
└── scripts/
    ├── 01_data_acquisition.R
    ├── 02_data_preprocessing.R
    ├── 03_exploratory_analysis.R
    ├── 04_feature_engineering.R
    ├── 05_random_forest_model.R
    ├── 06_model_evaluation.R
    ├── 07_variable_importance.R
    └── 08_visualization.R
```

---

## 14. Reproducibility and Limitations

The complete analytical workflow will be developed in R to facilitate reproducibility.

NASA POWER provides gridded meteorological estimates rather than direct measurements from conventional meteorological stations. Consequently, the model will primarily evaluate its ability to predict NASA POWER-derived temperature values.

The research does not constitute an independent validation of station-observed temperatures unless additional observational datasets become available.

Furthermore, the prediction design will explicitly distinguish between contemporaneous meteorological estimation and genuine future temperature forecasting. Predictors unavailable at the forecast issue time will not be used in a future forecasting configuration.

The final interpretation will consider the spatial resolution, temporal characteristics, and potential uncertainties of the input dataset.

---

## 15. Conclusion

This research establishes a machine learning framework for investigating daily mean temperature prediction across nine provinces in Southeastern Türkiye during 1981–2025.

By combining meteorological predictors, antecedent temperature information, Random Forest regression, and temporal model evaluation, the study aims to provide a detailed assessment of prediction performance across different regional and seasonal conditions.

The findings will contribute to the understanding of machine learning applications in climatological research and provide a reproducible foundation for further regional meteorological modelling.

---

**Prepared by Ahmet Solmaz**

*Geography | Climatology | Hydroclimatic Research | Machine Learning*

