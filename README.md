# Scam Calls in the Age of AI

**Raymond Santiago Flores · STAT 4996 Capstone · Spring 2026 · University of Virginia**

A statistical analysis of AI-driven fraud trends across the United States, combining data from the FTC Consumer Sentinel Network, the FBI Internet Crime Complaint Center (IC3), and the U.S. Census Bureau. The project includes regression modeling of fraud-related financial losses and an interactive Shiny dashboard for geographic and temporal exploration.

---

## Overview

With the rise of generative AI tools since 2022, phone scams and AI-assisted fraud have grown substantially more sophisticated. This project asks: *What demographic, economic, and temporal factors predict the volume of fraud losses reported at the state level — and has the post-2022 "AI era" measurably shifted those patterns?*

---

## Key Deliverables

| Deliverable | Description |
|---|---|
| `Shiny_App_Capstone.R` | Interactive dashboard — geographic fraud map + trend analysis by state and category |
| `Capstone Modeling.Rmd` | Regression modeling report — multiple linear regression, stepwise selection, diagnostics |
| `CapstoneMod1.R` | Standalone modeling script — model fitting, Durbin-Watson, Shapiro-Wilk diagnostics |

---

## Data Sources

- **FTC Consumer Sentinel Network (CSN)** — state-level fraud reports by category (2017–2024), including DNC (Do Not Call) complaint breakdowns by call type (robocall, live caller)
- **FBI Internet Crime Complaint Center (IC3) Annual Reports** — cybercrime victim counts, loss amounts, and complaint categories by state (2019–2024)
- **U.S. Census Bureau** — county and state demographic data: age distribution, educational attainment, median earnings by education level
- **APWG eCrime Trends Report Q4 2024** — phishing and cybercrime benchmark statistics

---

## Methods & Technical Stack

- **Language:** R
- **Key packages:** `shiny`, `ggplot2`, `plotly`, `maps`, `dplyr`, `janitor`, `lmtest`, `tidyverse`
- **Statistical methods:**
  - Multiple linear regression with `ai_period` indicator variable (pre/post-2022)
  - Backward stepwise model selection via `step()`
  - Durbin-Watson test for autocorrelation in residuals
  - Shapiro-Wilk normality test
  - Variance inflation diagnostics

---

## Shiny Dashboard Features

**Tab 1 — Fraud Map**
- Choropleth map of the continental U.S. using `plotly` and the `maps` package
- Dropdown filter by theft category (impersonation, tech support, confidence/romance fraud, etc.)
- Reports normalized per 100k population

**Tab 2 — Trend Analysis**
- Time series of total fraud reports (2017–2024) by state
- Overlaid robocall proportion trend to visualize the shift in call delivery method
- Checkbox filter for metrics displayed

---

## Key Modeling Findings

The final model (`mod2`, backward stepwise from a full specification) incorporated:
- Year and `ai_period` indicator
- Age cohort shares (15–19, 55–84)
- Educational attainment and median earnings by degree level
- IC3 complaint categories: identity theft, tech support, confidence/romance, data breach
- DNC complaint categories: medical/prescriptions, imposters, debt reduction

Diagnostic flags: high RSE (losses in millions — expected given skew in large-population states), Durbin-Watson suggesting independence of residuals, potential non-linearity in the AI–fraud relationship.

---

## Repository Structure

```
├── Shiny_App_Capstone.R           # Interactive dashboard
├── Capstone Modeling.Rmd          # Full regression report (R Markdown)
├── CapstoneMod1.R                 # Modeling script
├── data/
│   ├── State_CSN.csv              # FTC Consumer Sentinel (cleaned)
│   ├── State Demographics.csv     # Census demographic panel
│   ├── County Analysis.csv        # County-level supplementary data
│   └── statedemo.csv              # State-level merged dataset
├── deliverables/
│   ├── TechnicalReport_4996.pdf
│   ├── NonTechnical_4996.pdf
│   └── Poster_4996.pdf
└── lit-review/                    # Referenced literature (IC3, FTC, APWG, NBER)
```

---

## About

Completed as the senior capstone project for STAT 4996 at the University of Virginia. Analysis covers the calendar years 2017–2024, with particular focus on the inflection point following the widespread availability of generative AI tools beginning in 2022.

**Author:** Raymond Santiago Flores | [raymondosf@gmail.com](mailto:raymondosf@gmail.com)
