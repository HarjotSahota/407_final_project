library(dplyr)
library(readr)
library(ggplot2)
set.seed(123)

nba <- read_csv("/Users/harjotsahota/Desktop/NBA_players_data.csv")

# Clean data
nba_clean <- nba %>%
  select(NAME, POS, GP, ApG) %>%
  filter(!is.na(NAME), !is.na(POS), !is.na(GP), !is.na(ApG), GP >= 20) %>%
  mutate(
    position_group = case_when(
      grepl("G", POS) ~ "Guard",
      grepl("F", POS) ~ "Forward",
      grepl("C", POS) ~ "Center",
      TRUE ~ NA_character_
    )
  ) %>%
  filter(!is.na(position_group))

# Population values
N <- nrow(nba_clean)
mu_true <- mean(nba_clean$ApG)

# Summary by position
position_summary <- nba_clean %>%
  group_by(position_group) %>%
  summarise(
    count = n(),
    mean_apg = mean(ApG),
    sd_apg = sd(ApG),
    .groups = "drop"
  )

print(N)
print(mu_true)
print(position_summary)

# Assists per game (by POS) plot
ggplot(nba_clean, aes(x = position_group, y = ApG)) +
  geom_boxplot() +
  labs(title = "Assists per Game by Position",
       x = "Position", y = "Assists per Game")

# SRS estimator
srs_estimate <- function(data, n) {
  sample_data <- slice_sample(data, n = n)
  mean(sample_data$ApG)
}

# Stratified estimator
stratified_estimate <- function(data, n) {
  strata_info <- data %>%
    count(position_group, name = "N_h") %>%
    mutate(
      W_h = N_h / sum(N_h),
      n_h = round(W_h * n)
    )
  
  difference <- n - sum(strata_info$n_h)
  strata_info$n_h[1] <- strata_info$n_h[1] + difference
  
  sampled_data <- bind_rows(
    lapply(1:nrow(strata_info), function(i) {
      data %>%
        filter(position_group == strata_info$position_group[i]) %>%
        slice_sample(n = strata_info$n_h[i])
    })
  )
  
  sampled_data %>%
    group_by(position_group) %>%
    summarise(ybar_h = mean(ApG), .groups = "drop") %>%
    left_join(strata_info, by = "position_group") %>%
    summarise(est = sum(W_h * ybar_h)) %>%
    pull(est)
}

# Simulation function
run_simulation <- function(data, n, R = 1000) {
  mu_true <- mean(data$ApG)
  
  srs_results <- replicate(R, srs_estimate(data, n))
  strat_results <- replicate(R, stratified_estimate(data, n))
  
  data.frame(
    Sample_Size = n,
    Method = c("SRS", "Stratified"),
    Mean_Estimate = c(mean(srs_results), mean(strat_results)),
    Bias = c(mean(srs_results) - mu_true, mean(strat_results) - mu_true),
    Variance = c(var(srs_results), var(strat_results)),
    MSE = c(mean((srs_results - mu_true)^2),
            mean((strat_results - mu_true)^2))
  )
}

# MSE Plot
ggplot(final_results, aes(x = factor(Sample_Size), y = MSE, fill = Method)) +
  geom_col(position = "dodge") +
  labs(
    title = "MSE by Method and Sample Size",
    x = "Sample Size",
    y = "MSE"
  )

# Count of players by position
ggplot(position_summary, aes(x = position_group, y = count, fill = position_group)) +
  geom_col() +
  labs(
    title = "Number of Players by Position",
    x = "Position",
    y = "Count"
  ) +
  scale_fill_manual(values = c(
    "Guard" = "blue",
    "Forward" = "orange",
    "Center" = "green"
  ))

# Histogram of assists per game
ggplot(nba_clean, aes(x = ApG)) +
  geom_histogram(bins = 15, fill = "skyblue", color = "black") +
  labs(
    title = "Distribution of Assists per Game",
    x = "Assists per Game",
    y = "Count"
  )

final_results <- bind_rows(
  run_simulation(nba_clean, 30),
  run_simulation(nba_clean, 50),
  run_simulation(nba_clean, 75)
)

print(final_results)