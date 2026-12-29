# Airbnb Factor Analysis Project
# Location isn't everything: host quality drives Airbnb ratings nearly twice as much

A factor analysis of Washington, D.C. Airbnb reviews, testing whether the six review sub-scores reduce to fewer, clearer scores for hosts.

## Question
Should the Airbnb product team show two factor-level scores alongside the six sub-scores hosts see today?

## Recommendation
Add two factor-level scores alongside the six sub-scores, shown as a comparison against nearby listings, starting with a controlled test before a full launch.

## Key findings
- **Two factors capture most of the information.** The six sub-scores reduce to two factors, host and property quality and location, which together explain 80% of their variance.
- **Two scores tell almost the whole story.** A regression on the two factors explains 86% of the overall rating, close to the 89% explained by all six sub-scores.
- **Hosts have a clear lever.** Host and property quality is about 1.85 times as strongly tied to the overall rating as location.
- **Neighborhood context matters.** Neighborhood explains 39% of the variation in the location factor, so comparing hosts with nearby listings is fairer than comparing them with the whole city.

## Dashboard
[View the concept dashboard](https://datastudio.google.com/reporting/20ad62d3-6f47-4d5d-8a48-0c2f476a6123)

![Dashboard screenshot](dashboard.png)

## Files
| File | What it is |
| --- | --- |
| `listings.csv` | Raw Inside Airbnb data, Washington, D.C., September 19, 2026 |
| `filtered_listings.sql` | SQLite query that filters to 4,041 listings with all six sub-scores and 10+ reviews |
| `filtered_listings.csv` | Output of the SQL filter, used by the R script |
| `airbnb_factor_analysis.R` | Standard error check, baseline regression, PCA, factor regression, neighborhood ANOVA, and dashboard data |

## How to run
1. Load `listings.csv` into SQLite and run `filtered_listings.sql`.
2. Export the result as `filtered_listings.csv`.
3. Run `airbnb_factor_analysis.R` from top to bottom (requires the `psych` package).

## Method
Inside Airbnb's September 2026 Washington, D.C. data, filtered in SQL to 4,041 listings with all six sub-scores and at least 10 reviews. In R: PCA (keeping components to 70% of variance), regressions comparing factor scores with the six sub-scores, an ANOVA by neighborhood, and a rerun at 50 reviews as a check.

## Limitations
One city and one snapshot (Washington, D.C., September 2026); numeric scores only, not written reviews. The second factor, mostly location, qualifies only under a variance cutoff of 70% or higher. The data shows association, not cause; a controlled test with hosts would confirm the effect.

## Data source
Data from [Inside Airbnb](https://insideairbnb.com/get-the-data/), used under their Creative Commons Attribution license.

## AI Diligence Statement
For this project, I used Claude (Anthropic). Claude helped plan the project, explained concepts and error messages, reviewed my code and writing, wrote some repetitive code, built four dashboard mockups from my design decisions, and polished my drafts.

I chose the question, the scope, and every analysis decision. I wrote most of the SQL queries and R code, and I interpreted all results. I built the Looker Studio dashboard and drafted the recommendation and summary. I also researched Airbnb's host tools, especially the Insights section, to verify the product details Claude described.

I ran all the code myself and verified results against my own output. I, James Puii, am responsible for the final work. This portfolio project applies concepts from my statistical programming class and was reviewed by Prof. Jason Choi.
