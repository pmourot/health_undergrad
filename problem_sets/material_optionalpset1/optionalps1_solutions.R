# Purpose: This code is the solution code for Problem Set 7, where we replicate some results from Anderson, Dobkin and Gross (2014).

# Load required libraries
library(haven)      # read .dta files
library(dplyr)      # data manipulation
library(ggplot2)    # plotting
library(patchwork)  # combine ggplots
library(estimatr)   # OLS with robust SE
library(modelsummary) # regression tables (esttab equivalent)
library(systemfit)  # SUR estimation

# ==============================================================================
# Set up data
# ==============================================================================

ed_data <- read_dta("ed_visit_data.dta")
inpatient_data <- read_dta("inpatient_visit_data.dta")

# Merge 1:1 on age_in_months
df <- left_join(ed_data, inpatient_data, by = "age_in_months")

# Generate variables
df <- df %>%
  mutate(
    age           = age_in_months / 12,
    age_23        = as.integer(age > 23),
    age_23_month  = (age_in_months - (12 * 23)) * age_23
  )

# ==============================================================================
# Question 1 — Figure 1: Emergency Department Visits
# ==============================================================================

# Helper function to build one panel
make_panel <- function(data, yvar, title_label) {
  yvar_sym <- sym(yvar)

  left  <- data %>% filter(age >= 22 & age <= 23)
  right <- data %>% filter(age >= 23 & age <= 24)

  ggplot() +
    # Left segment: scatter + linear fit
    geom_point(data = left,  aes(x = age, y = !!yvar_sym), size = 0.8, alpha = 0.7) +
    geom_smooth(data = left,  aes(x = age, y = !!yvar_sym),
                method = "lm", se = FALSE, color = "blue", linewidth = 0.8) +
    # Right segment: scatter + linear fit (exclude age == 23 from fit)
    geom_point(data = right, aes(x = age, y = !!yvar_sym), size = 0.8, alpha = 0.7) +
    geom_smooth(data = right %>% filter(age != 23),
                aes(x = age, y = !!yvar_sym),
                method = "lm", se = FALSE, color = "red", linewidth = 0.8) +
    labs(title = title_label) +
    theme_bw() +
    theme(
      plot.background   = element_rect(fill = "white", color = NA),
      panel.grid        = element_blank(),
      legend.position   = "none",
      axis.text         = element_text(size = 7),
      plot.title        = element_text(size = 8, color = "black")
    )
}

panel_A <- make_panel(df, "self_all_np",   "A. Share Uninsured")
panel_B <- make_panel(df, "priv_all_np",   "B. Privately Insured")
panel_C <- make_panel(df, "medi_all_np",   "C. Share on Medicaid")
panel_D <- make_panel(df, "o_ins_all_np",  "D. Share with Other Insurance")
panel_E <- make_panel(df, "all_np",        "E. Visits per 10,000 Person Years")

fig1 <- (panel_A | panel_B) / (panel_C | panel_D) / (panel_E | plot_spacer()) +
  plot_annotation(
    title = "FIGURE 1: Emergency Department Visits",
    theme = theme(
      plot.title      = element_text(size = 9, color = "black"),
      plot.background = element_rect(fill = "white", color = NA)
    )
  )

ggsave("Fig_1.png", plot = fig1, width = 4.5, height = 6, dpi = 150)

# ==============================================================================
# Question 3 — Regression tables
# ==============================================================================

df_q3 <- df %>%
  filter(age_in_months >= (22 * 12 + 1) & age_in_months <= (24 * 12))

# Helper: run OLS and return model with log-transformed outcome
run_log_reg <- function(data, outcome) {
  data <- data %>% mutate(log_y = log(.data[[outcome]]))
  lm(log_y ~ age_23 + age_in_months + age_23_month, data = data)
}

# ---- Row 1: ED visits -------------------------------------------------------
ed_outcomes <- c("all_np", "all_np_pub", "all_np_non_prof", "all_np_for_prof")
ed_models <- setNames(lapply(ed_outcomes, run_log_reg, data = df_q3), ed_outcomes)

cat("\n--- ED Visits ---\n")
modelsummary(
  ed_models,
  coef_map    = c("age_23" = "age_23"),
  statistic   = c("({std.error})", "p = {p.value}"),
  fmt         = "%.4f",
  title       = "ED Visits",
  col.names   = c("All", "Public", "Non-profit", "For-profit"),
  gof_omit    = ".*"
)

# ---- Row 2: All inpatient visits --------------------------------------------
inp_outcomes <- c("tot_all_np", "tot_all_np_pub", "tot_all_np_non_prof", "tot_all_np_for_prof")
inp_models <- setNames(lapply(inp_outcomes, run_log_reg, data = df_q3), inp_outcomes)

cat("\n--- All Inpatient Visits ---\n")
modelsummary(
  inp_models,
  coef_map    = c("age_23" = "age_23"),
  statistic   = c("({std.error})", "p = {p.value}"),
  fmt         = "%.4f",
  title       = "All Inpatient Visits",
  col.names   = c("All", "Public", "Non-profit", "For-profit"),
  gof_omit    = "AIC|BIC|Log|RMSE|R2 Adj"
)

# ---- Row 3: Inpatient via ED ------------------------------------------------
ed_in_outcomes <- c("tot_all_np_ed", "tot_all_np_pub_ed",
                    "tot_all_np_non_prof_ed", "tot_all_np_for_prof_ed")
ed_in_models <- setNames(lapply(ed_in_outcomes, run_log_reg, data = df_q3), ed_in_outcomes)

cat("\n--- Inpatient Visits Through ED ---\n")
modelsummary(
  ed_in_models,
  coef_map    = c("age_23" = "age_23"),
  statistic   = c("({std.error})", "p = {p.value}"),
  fmt         = "%.4f",
  title       = "Inpatient Visits Through ED",
  col.names   = c("All", "Public", "Non-profit", "For-profit"),
  gof_omit    = "AIC|BIC|Log|RMSE|R2 Adj"
)

# ---- Row 4: Inpatient NOT via ED --------------------------------------------
ned_outcomes <- c("tot_all_np_ned", "tot_all_np_pub_ned",
                  "tot_all_np_non_prof_ned", "tot_all_np_for_prof_ned")
ned_models <- setNames(lapply(ned_outcomes, run_log_reg, data = df_q3), ned_outcomes)

cat("\n--- Inpatient Visits Not Through ED ---\n")
modelsummary(
  ned_models,
  coef_map    = c("age_23" = "age_23"),
  statistic   = c("({std.error})", "p = {p.value}"),
  fmt         = "%.4f",
  title       = "Inpatient Visits Not Through ED",
  col.names   = c("All", "Public", "Non-profit", "For-profit"),
  gof_omit    = "AIC|BIC|Log|RMSE|R2 Adj"
)

# ==============================================================================
# Question 4 — Seemingly Unrelated Regressions (SUR) + cross-equation test
# ==============================================================================

df_q3 <- df_q3 %>%
  mutate(
    log_all_np_pub      = log(all_np_pub),
    log_all_np_for_prof = log(all_np_for_prof)
  )

sur_formula <- list(
  pub      = log_all_np_pub      ~ age_23 + age_in_months + age_23_month,
  for_prof = log_all_np_for_prof ~ age_23 + age_in_months + age_23_month
)

sur_fit <- systemfit(sur_formula, method = "SUR", data = df_q3)
summary(sur_fit)

# Test: beta_pub[age_23] == beta_for_prof[age_23]
# (Equivalent to Stata's: test _b[eq1:age_23] == _b[eq2:age_23])
library(car)
linearHypothesis(sur_fit, "pub_age_23 - for_prof_age_23 = 0")