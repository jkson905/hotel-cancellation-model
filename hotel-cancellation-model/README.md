# Hotel Cancellation Model

Which hotel bookings are likely to be cancelled? This project uses logistic regression in R on 119,386 real bookings to find out.

**Result:** the best model is right on 77% of bookings it has never seen, compared with 63% for always guessing "not cancelled". When it flags a booking, that booking really was cancelled 99% of the time.

![Cancellation rate by how far ahead the room was booked](figures/cancel_rate_by_lead_time.png)

## What I found

- **Booking early means cancelling more.** Rooms booked within a week of arrival were cancelled 10% of the time. Rooms booked more than a year ahead were cancelled 68% of the time.
- **Special requests are a good sign.** In model 1, each extra request lowers the odds of cancelling by about 31%.
- **Past behavior repeats.** Guests with earlier cancellations are more likely to cancel again.
- **Non-refundable bookings look strange.** 99% of them were cancelled, which is the opposite of what I would expect. I would ask the hotel how these were recorded before using this in a real decision.

## How the models compare

Each model was trained on 80% of the bookings and tested on the other 20%.

| Model | Accuracy | Cancellations caught | Flagged bookings that really cancelled |
|---|---|---|---|
| Always guess "not cancelled" | 63.3% | 0% | n/a |
| Model 1: lead time, past cancellations, deposit, requests | 75.9% | 38.3% | 90.8% |
| Model 2: hotel type, guest history, deposit, requests | 77.1% | 38.0% | 99.0% |

**The main limit:** both models miss about 6 in 10 cancellations, and much of what they catch comes from the non-refundable deposit field.

## What I would try next

- Lower the 50% cutoff to catch more cancellations, and weigh that against more false alarms
- Fit a model without the deposit field to see how much the result depends on it
- Compare against a decision tree or random forest

## Run it yourself

You need [R](https://www.r-project.org/) and the tidyverse package (`install.packages("tidyverse")`). From this folder:

```
Rscript R/01_explore.R
Rscript R/02_model.R
```

| File | What it does |
|---|---|
| `R/01_explore.R` | Summarizes cancellations and makes the chart |
| `R/02_model.R` | Trains both models and scores them |
| `data/hotel_bookings.csv` | Cleaned bookings, one row each |

## Data

Bookings from two hotels in Portugal, due to arrive between July 2015 and August 2017. The version here has fewer columns than the original, some recoded as 0 or 1, and rows with missing values removed.

Source: Antonio N, de Almeida A, Nunes L. [Hotel booking demand datasets](https://doi.org/10.1016/j.dib.2018.11.126). *Data in Brief*, 2019;22:41–49. Shared under [CC BY 4.0](https://creativecommons.org/licenses/by/4.0/).

This began as an assignment in a business analytics class at St. Norbert College.
