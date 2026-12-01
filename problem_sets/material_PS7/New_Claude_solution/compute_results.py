"""
Helper script (Python) to compute actual numbers the solutions write-up needs.
The deliverable solution is the R script 'problem_set7_optional_solutions.R' in
this same folder. This Python script is used only to verify the numeric results
because R is not installed in the Cowork sandbox.
"""
import pandas as pd
import numpy as np
import statsmodels.api as sm
import os, json

root = "/sessions/eager-funny-johnson/mnt/problem_sets/material_PS7"
out = "/sessions/eager-funny-johnson/mnt/problem_sets/material_PS7/New_Claude_solution"

# ---- 1. Load CMS PUF ------------------------------------------------------
usecols = ["Rndrng_NPI","Rndrng_Prvdr_Ent_Cd","Rndrng_Prvdr_Zip5",
           "Rndrng_Prvdr_Type","HCPCS_Cd","Tot_Srvcs","Avg_Mdcr_Alowd_Amt"]
print("Loading CMS file...")
cms = pd.read_csv(os.path.join(root,
    "Medicare_Physician_Other_Practitioners_by_Provider_and_Service_2017.csv"),
    usecols=usecols, dtype={"Rndrng_Prvdr_Zip5":"string"}, low_memory=True)
print("rows:", len(cms))
print("distinct NPIs (all):", cms["Rndrng_NPI"].nunique())
print("distinct HCPCS:", cms["HCPCS_Cd"].nunique())

cms_i = cms[cms["Rndrng_Prvdr_Ent_Cd"]=="I"].copy()
print("distinct NPIs (individual):", cms_i["Rndrng_NPI"].nunique())

cms_i["rev"] = cms_i["Tot_Srvcs"]*cms_i["Avg_Mdcr_Alowd_Amt"]
rev = cms_i.groupby("Rndrng_NPI")["rev"].sum()
print("Mean Medicare rev per individual physician:", rev.mean())
print("Median Medicare rev per individual physician:", rev.median())

# Top specialties by distinct NPIs (in CMS PUF individuals)
spec_counts_cms = (cms_i.groupby("Rndrng_Prvdr_Type")["Rndrng_NPI"]
                   .nunique().sort_values(ascending=False))
print("\nTop 10 specialties in CMS PUF (individual providers):")
print(spec_counts_cms.head(10))

# ---- NPPES file -----------------------------------------------------------
print("\nLoading NPPES...")
nppes = pd.read_csv(os.path.join(root,"NPPES_individuals_MDDO.csv"),
                    dtype={"ZIP_CODE":"string"}, low_memory=False)
print("rows:", len(nppes), " distinct npi:", nppes["npi"].nunique())
print("distinct ptax_label:", nppes["ptax_label"].nunique())
print("distinct ptax_classification:", nppes["ptax_classification"].nunique())

# Top 10 physician specialties from NPPES (using ptax_classification which is the specialty)
spec_counts_nppes = (nppes.groupby("ptax_classification")["npi"]
                     .nunique().sort_values(ascending=False))
print("\nTop 10 ptax_classification NPPES:")
print(spec_counts_nppes.head(10))
spec_counts_label = (nppes.groupby("ptax_label")["npi"]
                     .nunique().sort_values(ascending=False))
print("\nTop 10 ptax_label NPPES:")
print(spec_counts_label.head(10))

# ---- HRR info and crosswalk ----------------------------------------------
hrr_info = pd.read_csv(os.path.join(root,"hrr_info.csv"))
print("\nhrr_info unique hrrnum:", hrr_info["hrrnum"].nunique())
print("hrr_info cols:", list(hrr_info.columns))

cw = pd.read_csv(os.path.join(root,"usps_zip_to_hrr_crosswalk.csv"),
                 dtype={"ZIP_CODE":"string"}, low_memory=False)
print("crosswalk hrrnum unique:", cw["hrrnum"].nunique(),
      " zips:", cw["ZIP_CODE"].nunique())

# ---- Pad zips and merge ---------------------------------------------------
nppes["zip5"] = nppes["ZIP_CODE"].astype("string").str.zfill(5)
cw["zip5"]    = cw["ZIP_CODE"].astype("string").str.zfill(5)

nppes_u = nppes[["npi","zip5","ptax_classification","ptax_label"]].drop_duplicates("npi")
m = nppes_u.merge(cw[["zip5","hrrnum"]].drop_duplicates("zip5"),
                  on="zip5", how="left")
print("NPPES unmatched to hrr:", m["hrrnum"].isna().sum(),
      "/", len(m))

# Apply restrictions: non-physician specialties to drop (common in taxonomy codes)
non_phys = set([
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
    "Student in an Organized Health Care Education/Training Program"
])
# Use ptax_classification as "specialty"
m["specialty"] = m["ptax_classification"]
phys = m[m["hrrnum"].notna() & ~m["specialty"].isin(non_phys)].copy()
phys["hrrnum"] = phys["hrrnum"].astype(int)
phys = phys.merge(hrr_info[["hrrnum","pop_2017"]], on="hrrnum", how="left")
print("Analysis NPIs:", len(phys))

# ---- Regressions ----------------------------------------------------------
def ols_log(spec):
    d = (phys[phys.specialty==spec].groupby("hrrnum").size()
         .rename("N").reset_index())
    d = d.merge(hrr_info[["hrrnum","pop_2017"]], on="hrrnum")
    d["lnN"]=np.log(d["N"]); d["lnpop"]=np.log(d["pop_2017"])
    X = sm.add_constant(d["lnpop"])
    r = sm.OLS(d["lnN"], X).fit()
    return r.params["lnpop"], len(d)

b_im, n_im = ols_log("Internal Medicine")
print(f"\nInternal Medicine OLS beta={b_im:.3f}, HRRs={n_im}")

# Cardiac surgery OLS
cs_name = "Surgery"  # placeholder
# find actual specialty label
print("\nsearching cardiac-ish names in phys.specialty:")
cand = [s for s in phys.specialty.unique() if "Cardi" in str(s) or "Surg" in str(s)]
print(cand[:30])
