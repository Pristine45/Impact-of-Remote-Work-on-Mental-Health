# Impact of Remote Work on Mental Health

Amdor Analytics data analytics case study: 5,000 employees, 19 fields, comparing onsite, hybrid and remote work.

## Objectives
1. Compare mental health condition rates across work setups
2. Compare stress, isolation, work-life balance, hours and meetings
3. Examine productivity change against setup, stress, resources and support
4. Identify risk factors and recommend interventions

## Key findings
- About 76% report a condition in every setup (Hybrid 75.7%, Remote 75.5%, Onsite 77.0%)
- Remote staff report the most isolation (41.4% high); onsite staff the highest burnout (27.0%)
- Working over 50 hours a week is the clearest risk signal
- Access to support resources did not mean lower stress

## Data quality
1,712 of 5,000 records fail the age vs experience check (flagged, retained). Satisfaction field is text, not the 1-5 scale in the dictionary. One blank isolation band corrected.

## Process
Excel (cleaning, Data Quality Log) → MySQL (analysis) → Power BI (4-page dashboard)

## Repository
- `data/` raw and cleaned datasets
- `sql/` analysis queries
- `dashboard/` Power BI file and screenshots
- `report/` full findings report
- `presentation/` slides

## Limitations
Self-reported, cross-sectional data; no formal significance tests; near-uniform splits suggest synthetic data.
