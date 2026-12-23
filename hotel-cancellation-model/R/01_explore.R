# Explore what cancelled bookings have in common.
# Run from the repository folder: Rscript R/01_explore.R

library(tidyverse)

bookings <- read_csv("data/hotel_bookings.csv", show_col_types = FALSE)

# Share of all bookings that were cancelled
bookings |>
  summarize(bookings = n(), cancel_rate = mean(is_canceled)) |>
  print()

# Cancellation rate by deposit type
bookings |>
  group_by(non_refund_deposit) |>
  summarize(bookings = n(), cancel_rate = mean(is_canceled)) |>
  print()

# Cancellation rate by how far ahead the guest booked
by_lead_time <- bookings |>
  mutate(
    booked_ahead = cut(
      lead_time,
      breaks = c(-1, 7, 30, 90, 180, 365, Inf),
      labels = c("0-7 days", "8-30 days", "31-90 days",
                 "91-180 days", "181-365 days", "Over a year")
    )
  ) |>
  group_by(booked_ahead) |>
  summarize(bookings = n(), cancel_rate = mean(is_canceled))

print(by_lead_time)

chart <- ggplot(by_lead_time, aes(x = cancel_rate, y = fct_rev(booked_ahead))) +
  geom_col(fill = "#2a78d6", width = 0.6) +
  geom_text(
    aes(label = scales::percent(cancel_rate, accuracy = 1)),
    hjust = -0.25, color = "#333333", size = 4
  ) +
  scale_x_continuous(expand = expansion(mult = c(0, 0.12))) +
  labs(
    title = "The earlier a room is booked, the more often it is cancelled",
    subtitle = "Share of bookings cancelled, by time between booking and arrival",
    x = NULL,
    y = NULL
  ) +
  theme_minimal(base_size = 13) +
  theme(
    panel.grid = element_blank(),
    axis.text.x = element_blank(),
    plot.title = element_text(face = "bold"),
    plot.title.position = "plot",
    plot.background = element_rect(fill = "white", color = NA)
  )

ggsave("figures/cancel_rate_by_lead_time.png", chart, width = 8, height = 4, dpi = 150)
