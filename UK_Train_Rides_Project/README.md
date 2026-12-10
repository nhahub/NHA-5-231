# UK Train Rides: Sales, Performance & Demand Forecasting

**DEPI – Digital Egypt Pioneers Initiative · Graduation Project**

This project analyses 31,653 UK train ticket purchases (January–April 2024). It finds what drives revenue, measures how reliable the service is and what delays cost in refunds, and forecasts rides, revenue and ticket-class demand for May 2024. The results are in a Power BI dashboard, a final report and a presentation.

![Project infographic](infographic/UK_Train_Rides_Infographic.png)

## Key results

| Metric | Value |
|---|---|
| Revenue analysed | £741,921 from 31,653 tickets |
| Journeys on time | 86.8% (7.2% delayed, 5.9% cancelled) |
| Revenue from disrupted journeys | 23.2% |
| Top revenue route | London Kings Cross → York (24.7% of revenue) |
| Most disrupted route | Liverpool Lime Street → London Euston (80% of journeys) |
| May 2024 forecast | 8,106 rides · £190,190 revenue |
| Forecast error on unseen data | 6.9% (rides, WAPE) |

## Team

| Member | Role |
|---|---|
| Ashraf Saeed Mohamed (Team Leader) | Data Cleaning & Preprocessing |
| Mariam Mohamed Taalab | Analysis Questions Specialist |
| Ahmed Samir | Prediction & Forecasting Specialist |
| Abdelrahman Mohamed Abdelmoneim | Power BI Dashboard Developer |
| Mohamed Saad Mohamed | Final Report Writer |

## Repository structure

```
├── data/
│   ├── railway.csv                    # raw dataset
│   ├── railway_data_dictionary.csv    # field descriptions
│   └── railway_clean.csv              # output of the cleaning notebook
├── notebooks/
│   ├── 01_Data_Preprocessing.ipynb    # Part 1: data cleaning
│   └── 03_Forecasting.ipynb           # Part 3: forecasting
├── analysis_questions/                # Part 2: analysis questions
├── power_query/
│   └── PowerQuery_Cleaning_Steps.pq   # the same cleaning in Power BI
├── dashboard/                         # Part 4: Power BI file, DAX measures, theme
├── outputs/
│   └── forecast_may_2024.csv          # daily forecast used by the dashboard
├── docs/                              # proposal, documentation, final report, diagrams
├── presentation/                      # final presentation (PPTX + PDF)
├── infographic/                       # one-slide project infographic
└── requirements.txt
```

## How to run

**Requirements:** Python 3.10 or newer, Jupyter, and Power BI Desktop (Windows) for the dashboard.

```bash
git clone <repository-url>
cd <repository-folder>
pip install -r requirements.txt
jupyter notebook
```

1. Open `notebooks/01_Data_Preprocessing.ipynb` and run all cells. It reads `data/railway.csv` and writes `data/railway_clean.csv`.
2. Open `notebooks/03_Forecasting.ipynb` and run all cells. It reads the clean data and writes `outputs/forecast_may_2024.csv`.
3. Open the `.pbix` file in `dashboard/` with Power BI Desktop. If the data paths differ on your machine, update them under **Transform data → Data source settings**.

To do the cleaning inside Power BI instead, paste `power_query/PowerQuery_Cleaning_Steps.pq` into a blank query (Advanced Editor) and change the file path in the `Source` step.

## Methods

- **Cleaning:** no rows removed; missing values filled by meaning; 8 delay-reason labels merged into 5; 961 overnight journeys corrected; 10 business-rule checks; 21 new analysis columns.
- **Forecasting:** daily series of rides, revenue and ticket classes; 5 models back-tested on April (mean, seasonal naive, Holt-Winters, two regressions); the regression with start-of-month flags was chosen (lowest error) and retrained on all four months.
- **Dashboard:** star schema (Railway fact table, Forecast table, Date table), about 40 DAX measures, 5 pages.

## Documentation

| Document | File |
|---|---|
| Project proposal | `docs/Project_Proposal.docx` |
| Project documentation | `docs/Project_Documentation.pdf` |
| Final report | `docs/` |
| Presentation | `presentation/UK_Train_Rides_Presentation.pptx` |
| Infographic | `infographic/UK_Train_Rides_Infographic.png` |

## Tech stack

Python · pandas · NumPy · matplotlib · scikit-learn · statsmodels · Jupyter · Power BI · Power Query (M) · DAX · GitHub
