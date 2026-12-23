# Predict cancellations with logistic regression.
# Run from the repository folder: Rscript R/02_model.R

library(tidyverse)

bookings <- read_csv("data/hotel_bookings.csv", show_col_types = FALSE) |>
  mutate(index = row_number())

# Hold out 20% of bookings so the models are tested on data they have not seen
set.seed(123)
train <- slice_sample(bookings, n = 95509)
test <- bookings[-train$index, ]

# Model 1: booking behavior
model_1 <- glm(
  is_canceled ~ lead_time + previous_cancellations +
    non_refund_deposit + total_of_special_requests,
  data = train, family = "binomial"
)

# Model 2: guest history and hotel type instead of lead time
model_2 <- glm(
  is_canceled ~ resort_hotel + is_repeated_guest + previous_cancellations +
    previous_bookings_not_canceled + non_refund_deposit +
    total_of_special_requests,
  data = train, family = "binomial"
)

summary(model_1)
summary(model_2)

# Odds ratios: above 1 means more likely to cancel, below 1 means less likely
round(exp(coef(model_1)), 3)
round(exp(coef(model_2)), 3)

# Score each model on the held-out bookings
score <- function(name, predicted, actual) {
  tibble(
    model = name,
    accuracy = mean(predicted == actual),
    # Of the bookings that really cancelled, how many did we catch?
    recall = sum(predicted == 1 & actual == 1) / sum(actual == 1),
    # Of the bookings we flagged, how many really cancelled?
    precision = sum(predicted == 1 & actual == 1) / sum(predicted == 1)
  )
}

predict_class <- function(model) {
  round(predict(model, newdata = test, type = "response"))
}

table(predicted = predict_class(model_1), actual = test$is_canceled)
table(predicted = predict_class(model_2), actual = test$is_canceled)

bind_rows(
  # Baseline: always guess "not cancelled"
  score("Baseline", rep(0, nrow(test)), test$is_canceled),
  score("Model 1", predict_class(model_1), test$is_canceled),
  score("Model 2", predict_class(model_2), test$is_canceled)
) |>
  mutate(across(where(is.numeric), \(x) round(x, 3))) |>
  print()
