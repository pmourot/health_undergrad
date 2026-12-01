# ---------------------------------------------------------------------------
# Optional Problem Set 7 -- Solutions (R)
# Introduction to Health Economics: EC 387 -- Spring 2026
# Professor Pauline Mourot
#
# This script carries out the data cleaning and analysis steps of the problem
# set, organised by the parts of the problem set (Part 1, 2, 3). Every block
# is commented so that you can see what each step does.
#
# Note: This code is a proposed solution. 
# There are many other ways to get to the same results.
# Other restriction choices could have been made too while remaining valid.
# ---------------------------------------------------------------------------

# ---- 0. Packages ----------------------------------------------------------
# data.table: fast reader (the CMS file is ~3GB with ~9.8M rows)
# fixest:     Poisson regression with very fast fixed-effects engine
# ggplot2:    figures
# stringr:    padding zip codes to 5 characters
library(data.table)
library(fixest)
library(ggplot2)
library(stringr)

root <- ".."                                    
out  <- "."                                     

# ---------------------------------------------------------------------------
# Part 1 -- Explorations
# ---------------------------------------------------------------------------

# ---- 1.(a)--(b) Load the CMS PUF -----------------------------------------
cms_cols <- c("Rndrng_NPI","Rndrng_Prvdr_Ent_Cd","Rndrng_Prvdr_Zip5",
              "Rndrng_Prvdr_Type","HCPCS_Cd","Tot_Srvcs","Avg_Mdcr_Alowd_Amt")
cms <- fread(file.path(root,
        "Medicare_Physician_Other_Practitioners_by_Provider_and_Service_2017.csv"),
        select = cms_cols)

nrow(cms)                            # 9,847,443 rows
uniqueN(cms$Rndrng_NPI)               # 1,032,911 distinct NPIs (all entities)

# Non-physician specialties and organisation-like entries to drop.
# This list is used in 1.(c) onwards whenever we want a physician-only sample.
non_phys <- c(
  "Nurse Practitioner","Physician Assistant",
  "Certified Registered Nurse Anesthetist (CRNA)",
  "Clinical Nurse Specialist","Clinical Social Worker",
  "Clinical Psychologist","Licensed Clinical Social Worker",
  "Physical Therapist in Private Practice","Occupational Therapist",
  "Speech Language Pathologist","Audiologist",
  "Registered Dietitian or Nutrition Professional",
  "Certified Nurse Midwife","Chiropractic","Optometry","Podiatry",
  "Oral Surgery (Dentist only)","Anesthesiologist Assistants",
  "Unknown Supplier/Provider","All Other Suppliers",
  "Ambulance Service Provider","Ambulance Service Supplier",
  "Ambulatory Surgical Center","Centralized Flu","Portable X-Ray",
  "Public Health Welfare Agency","Rural Health Clinic",
  "Slide Preparation Facility",
  "Independent Diagnostic Testing Facility (IDTF)",
  "Hospice and Palliative Care","Multispecialty ClinicGroup Practice",
  "Pharmacist","Mammography Screening Center","Opioid Treatment Program",
  "Marriage and Family Therapist","Mental Health Counselor",
  "Anesthesiology Assistant","Mass Immunizer Roster Biller",
  "Independent Medical Examiner",
  "Student in an Organized Health Care Education/Training Program")

# ---- 1.(c) Summary statistics AFTER restricting to physicians ------------
# Step 1: individual providers only (Ent_Cd == "I"); "O" = organisation
cms_i <- cms[Rndrng_Prvdr_Ent_Cd == "I"]
uniqueN(cms_i$Rndrng_NPI)             # 971,638 distinct individual NPIs

# Step 2: drop non-physician specialties (defined above) -- this is the
# physician-only working sample referenced from 1.(c) onwards.
cms_p <- cms_i[!(Rndrng_Prvdr_Type %in% non_phys)]
uniqueN(cms_p$Rndrng_NPI)             # 606,409 distinct physician NPIs
uniqueN(cms_p$HCPCS_Cd)               # 5,564 distinct HCPCS procedure codes
uniqueN(cms_p$Rndrng_Prvdr_Type)      # 68 distinct physician specialties

# Total Medicare revenue per physician
# = sum over (procedure x place) of services x average Medicare allowed amount
cms_p[, rev := Tot_Srvcs * Avg_Mdcr_Alowd_Amt]
rev_phys <- cms_p[, .(rev = sum(rev, na.rm = TRUE)), by = Rndrng_NPI]
summary(rev_phys$rev)                 # mean ~ $126.9k, median ~ $61.3k

# ---- 1.(d) Distinct physicians per specialty (CMS PUF) -------------------
spec_counts <- cms_p[, .(n = uniqueN(Rndrng_NPI)),
                     by = Rndrng_Prvdr_Type][order(-n)]
head(spec_counts, 10)                 # top-10 physician specialties

# Export a LaTeX-ready top-10 table (optional)
top10 <- head(spec_counts, 10)
writeLines(
  c("\\begin{tabular}{lr}\\toprule",
    "Specialty & \\# physicians \\\\ \\midrule",
    paste0(top10$Rndrng_Prvdr_Type, " & ",
           formatC(top10$n, big.mark = ",", format = "d"), " \\\\"),
    "\\bottomrule\\end{tabular}"),
  file.path(out,"top10_cms.tex"))

# ---- 1.(e) NPPES --------------------------------------------------------
# Colleague sent the NPPES file restricted to individual MDs and DOs
nppes <- fread(file.path(root,"NPPES_individuals_MDDO.csv"),
               colClasses = c(ZIP_CODE = "character"))
uniqueN(nppes$npi)                    # 948,380 physicians (more than CMS because
                                      # physicians who don't bill Medicare are now in)
uniqueN(nppes$specialty_label)             # 171 distinct specialty labels

# Top 10 specialties in NPPES (one row per NPI)
nppes_u <- unique(nppes, by = "npi")
spec_nppes <- nppes_u[, .(n = .N), by = specialty_label][order(-n)]
head(spec_nppes, 10)

# Export a LaTeX-ready top-10 NPPES table
top10n <- head(spec_nppes, 10)
writeLines(
  c("\\begin{tabular}{lr}\\toprule",
    "Specialty & \\# physicians \\\\ \\midrule",
    paste0(top10n$specialty_label, " & ",
           formatC(top10n$n, big.mark = ",", format = "d"), " \\\\"),
    "\\bottomrule\\end{tabular}"),
  file.path(out,"top10_nppes.tex"))

# ---------------------------------------------------------------------------
# Part 2 -- Data cleaning
# ---------------------------------------------------------------------------

# ---- 2.(b) HRR info and crosswalk ----------------------------------------
hrr_info <- fread(file.path(root,"hrr_info.csv"))
cw       <- fread(file.path(root,"usps_zip_to_hrr_crosswalk.csv"),
                  colClasses = c(ZIP_CODE = "character"))

uniqueN(hrr_info$hrrnum)              # 306 HRRs (Dartmouth Atlas definition)
uniqueN(cw$hrrnum)                    # 306 HRRs in the crosswalk

# ---- 2.(c) Merge crosswalk onto NPPES ------------------------------------
# Make both zip codes 5-character strings with leading zeros.
nppes_u[, zip5 := str_pad(as.character(ZIP_CODE), 5, pad = "0")]
cw[,      zip5 := str_pad(as.character(ZIP_CODE), 5, pad = "0")]

phys <- merge(nppes_u[, .(npi, zip5, specialty = specialty_label)],
              unique(cw[, .(zip5, hrrnum)], by = "zip5"),
              by = "zip5", all.x = TRUE)

sum(is.na(phys$hrrnum))               # ~12k NPIs don't match (PR, territories,
                                      # APO/FPO, malformed zips)

# ---- 2.(d) Merge HRR population ------------------------------------------
phys <- merge(phys, hrr_info[, .(hrrnum, pop_2017)],
              by = "hrrnum", all.x = TRUE)

# ---- 2.(e) Apply restrictions --------------------------------------------
phys <- phys[!is.na(hrrnum) & !(specialty %in% non_phys)]

# ---- 2.(f) Final analysis file (1 row per physician) ---------------------
# Already at the physician level by construction. Keep tidy column order:
phys <- phys[, .(npi, zip5, hrrnum, pop_2017, specialty)]
nrow(phys)                            # ~936k physicians

# ---------------------------------------------------------------------------
# Part 3 -- Analysis
# ---------------------------------------------------------------------------

# Convenient helper: collapse phys to (hrr, specialty) counts and pad zeros
make_panel <- function(spec) {
  d <- phys[specialty == spec, .(N = .N), by = hrrnum]
  d <- merge(hrr_info[, .(hrrnum, pop_2017)], d, by = "hrrnum", all.x = TRUE)
  d[is.na(N), N := 0]
  d[, lnpop := log(pop_2017)]
  d
}

# ---- 3.(a) OLS for Internal Medicine -------------------------------------
d_im <- make_panel("Internal Medicine")
d_im[N > 0, lnN := log(N)]
fit_im <- lm(lnN ~ lnpop, data = d_im[N > 0])
summary(fit_im)                       # beta ~ 1.20

# ---- 3.(b) OLS for transplant surgery (positives only) -------------------
# NPPES label for transplant surgeons:
TS <- "Transplant Surgery"
d_ts <- make_panel(TS)
d_ts[N > 0, lnN := log(N)]
fit_ts_ols <- lm(lnN ~ lnpop, data = d_ts[N > 0])
summary(fit_ts_ols)                   # beta ~ 0.87, only 125 HRRs
d_ts[N == 0, .N]                      # 181 HRRs with zero transplant surgeons
sum(d_ts$N)                           # ~784 transplant surgeons nationally

# ---- 3.(c) Poisson for transplant surgery on all 306 HRRs ----------------
# fixest::fepois estimates  ln E[N|lnpop] = a + beta * lnpop  directly.
# This uses all 306 HRRs, including the 181 HRRs with zero transplant surgeons.
fit_ts_pois <- fepois(N ~ lnpop, data = d_ts)
summary(fit_ts_pois)                  # beta ~ 1.40 (much larger than OLS!)

# ---- 3.(d) Poisson for every specialty -----------------------------------
specs <- unique(phys$specialty)
rows  <- vector("list", length(specs))
for (i in seq_along(specs)) {
  d <- make_panel(specs[i])
  if (sum(d$N) < 5) next              # skip extremely rare specialties
  fit <- tryCatch(fepois(N ~ lnpop, data = d), error = function(e) NULL)
  if (is.null(fit)) next
  rows[[i]] <- data.table(specialty = specs[i],
                          beta      = as.numeric(coef(fit)["lnpop"]),
                          n_total   = sum(d$N))
}
elast <- rbindlist(rows)
fwrite(elast, file.path(out,"elasticities.csv"))
summary(elast$beta)                   # min 0.77, max 1.86, median ~1.18

# ---- 3.(e) Histogram of elasticities -------------------------------------
p_hist <- ggplot(elast, aes(x = beta)) +
  geom_histogram(bins = 25, fill = "#4575b4", colour = "white") +
  geom_vline(xintercept = 1, colour = "red", linetype = "dashed") +
  labs(x = "Population elasticity (Poisson)",
       y = "Number of specialties",
       title = "Distribution of population elasticities across specialties") +
  theme_minimal(base_size = 12)
ggsave(file.path(out,"elasticity_hist.pdf"), p_hist, width = 8, height = 5)

# ---- 3.(f) Scatter: elasticity vs. specialty size ------------------------
p_sc <- ggplot(elast, aes(x = log(n_total), y = beta)) +
  geom_point(alpha = 0.6, colour = "#2c7fb8") +
  geom_smooth(method = "lm", se = FALSE, colour = "black") +
  geom_hline(yintercept = 1, colour = "red", linetype = "dashed") +
  labs(x = "log(total number of physicians in specialty)",
       y = "Population elasticity",
       title = "Population elasticity vs. specialty size") +
  theme_minimal(base_size = 12)
ggsave(file.path(out,"elasticity_scatter.pdf"), p_sc, width = 8, height = 5)

# ---- 3.(g) Regress elasticity on log-size --------------------------------
fit_scatter <- lm(beta ~ log(n_total), data = elast)
summary(fit_scatter)                  # slope ~ -0.042, t ~ -6.6, R^2 ~ 0.21
