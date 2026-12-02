# The Association Between Parent-Adolescent Relationships and Accumulation of Behavioral Risk Factors for Non-Communicable Diseases in Indonesian School Adolescents: An Analysis of 2023 GSHS Data

![Research](https://img.shields.io/badge/Research-Undergraduate%20Thesis-blue)
![Software](https://img.shields.io/badge/Software-Stata-1f6feb)
![Dataset](https://img.shields.io/badge/Dataset-GSHS%20Indonesia%202023-orange)

---

This repository accompanies the undergraduate thesis (*Skripsi*) conducted at the Department of Epidemiology, Faculty of Public Health, Universitas Indonesia:

> **Ursula Sekarputri Nathania** (2026). *Hubungan Orang Tua-Remaja dengan Akumulasi Faktor Risiko Perilaku PTM pada Remaja Sekolah di Indonesia: Analisis Data GSHS 2023* [The Association Between Parent-Adolescent Relationships and Accumulation of Behavioral Risk Factors for Non-Communicable Diseases in Indonesian School Adolescents: An Analysis of 2023 GSHS Data]. Supervised by **Rizka Maulida, S.K.M., M.H.Sc., Ph.D.**

---

## Research Overview

This study examines the association between four dimensions of parent-adolescent relationships and the accumulation of behavioral risk factors for non-communicable diseases (NCDs) among school adolescents in Indonesia, using data from the 2023 Global School-based Student Health Survey (GSHS).

## Research Objectives

The study examines four dimensions of parent-adolescent relationships separately:

| Dimension | GSHS Item |
|---|---|
| **Academic monitoring** | Q74 (checked homework) |
| **Leisure-time monitoring** | Q75 (knew free-time activities) |
| **Problem understanding** | Q73 (understood problems/worries) |
| **Respect for privacy** | Q76 (went through things without approval) |

Each dimension is analyzed independently in relation to the accumulation of behavioral NCD risk factors.

## Outcome Variable

The primary outcome is the accumulation of seven behavioral risk factors associated with non-communicable diseases:

| Risk Factor | GSHS Item | At-Risk Definition (`1`) |
|---|---|---|
| **Smoking** | Q37 | Smoked ≥1 day in the past 30 days |
| **Alcohol consumption** | Q45 | Consumed ≥1 alcoholic drink on ≥1 day in the past 30 days |
| **Insufficient fruit consumption** | Q6 | Ate fruit <2 times/day in the past 7 days |
| **Insufficient vegetable consumption** | Q7 | Ate vegetables <3 times/day in the past 7 days |
| **Sugary drink consumption** | Q9 | Drank sugary drinks ≥1 time/day in the past 7 days |
| **Insufficient physical activity** | Q64 | Active (≥60 min/day) on <5 days in the past 7 days |
| **Sedentary behavior** | Q68 | Spent ≥3 hours/day sitting (outside school and homework) |

Each risk factor is coded as a binary indicator. The indicators are summed to obtain the total number of accumulated behavioral risk factors, ranging from 0 to 7.

The number of accumulated risk factors is categorized into:

| Category | Number of risk factors |
|---|---|
| Not high | 0–4 |
| High | 5–7 |

## Survey Design and Statistical Analysis

The 2023 Global School-based Student Health Survey (GSHS) employed a two-stage cluster sampling design. Therefore, the analysis accounts for the complex survey design.

The survey design was specified in Stata using the `svyset` command, incorporating sampling weights, primary sampling units (PSUs), and stratification:

```stata
svyset psu [pweight=weight], strata(stratum)
```

Sampling weights were incorporated to account for the sampling design and unequal probabilities of selection. The specification of PSUs and strata allows the survey design to be considered in variance estimation when survey-adjusted analytical commands are used.

All statistical analyses were conducted using Stata.

### Missing Data Handling

Respondents with missing data on one or more study variables were not physically dropped from the original dataset. Instead, complete-case analysis was performed using Stata's `subpop()` option to define the analytical subpopulation while preserving the original survey design structure for variance estimation.

## Data Availability

The raw **2023 Global School-based Student Health Survey (GSHS) Indonesia** dataset is not included in this repository due to institutional data-sharing regulations and ethical clearance requirements (Research and Community Engagement Ethical Committee, Faculty of Public Health, Universitas Indonesia — No. `Ket610/UN2.F10.ETK/PPM.00.02/2026`).

- **GSHS Indonesia 2023 Dataset:** Restricted secondary survey data (conducted by BRIN in collaboration with WHO and US CDC) obtainable via formal data access request to **Pusat Riset Kesehatan Masyarakat dan Gizi, Badan Riset dan Inovasi Nasional (BRIN)**.

## Repository Contents

```text
├── data/
│   └── .gitkeep                    # Directory for authorized GSHS 2023 .dta file (ignored by Git)
├── scripts/
│   └── analisis_gshs_2023.do       # Stata do-file for data cleaning, svyset, and statistical analyses
├── .gitignore                      # Excludes raw/processed .dta datasets and Stata log files
└── README.md                       # Study overview, methodology, and data access documentation
```

## Contact

**Ursula Sekarputri Nathania**  
Department of Epidemiology, Faculty of Public Health, Universitas Indonesia (FKM UI)  
Email: ursulanathania20@gmail.com
