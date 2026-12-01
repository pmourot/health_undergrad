"""Full analysis run with Python to produce numbers + figures for the write-up.
Mirrors the logic of the R solution script."""
import pandas as pd, numpy as np, os, json
import statsmodels.api as sm
import matplotlib
matplotlib.use("Agg")
import matplotlib.pyplot as plt

root = "/sessions/eager-funny-johnson/mnt/problem_sets/material_PS7"
out  = os.path.join(root,"New_Claude_solution")
os.makedirs(out, exist_ok=True)

# --- Load NPPES ---
nppes = pd.read_csv(os.path.join(root,"NPPES_individuals_MDDO.csv"),
                    dtype={"ZIP_CODE":"string"}, low_memory=False)
nppes = nppes.drop_duplicates("npi").copy()
nppes["zip5"] = nppes["ZIP_CODE"].astype("string").str.zfill(5)

hrr_info = pd.read_csv(os.path.join(root,"hrr_info.csv"))
cw       = pd.read_csv(os.path.join(root,"usps_zip_to_hrr_crosswalk.csv"),
                       dtype={"ZIP_CODE":"string"}, low_memory=False)
cw["zip5"] = cw["ZIP_CODE"].astype("string").str.zfill(5)
cw_u = cw[["zip5","hrrnum"]].drop_duplicates("zip5")

# --- Merge ---
phys = nppes[["npi","zip5","ptax_label"]].merge(cw_u,on="zip5",how="left")
unmatched = phys["hrrnum"].isna().sum()

non_phys = set([
    "Nurse Practitioner","Physician Assistant",
    "Certified Registered Nurse Anesthetist (CRNA)",
    "Clinical Nurse Specialist","Registered Dietitian or Nutrition Professional",
    "Anesthesiology Assistant","Mass Immunizer Roster Biller",
    "Independent Medical Examiner",
    "Student in an Organized Health Care Education/Training Program"
])
# Since NPPES already restricts to MD/DO, most rows are physician specialties.
phys = phys.rename(columns={"ptax_label":"specialty"})
phys = phys[phys["hrrnum"].notna() & ~phys["specialty"].isin(non_phys)].copy()
phys["hrrnum"] = phys["hrrnum"].astype(int)
phys = phys.merge(hrr_info[["hrrnum","pop_2017"]], on="hrrnum", how="left")
nphys = len(phys)

# --- Internal Medicine OLS ---
def ols(spec):
    d = phys[phys.specialty==spec].groupby("hrrnum").size().rename("N").reset_index()
    d = d.merge(hrr_info[["hrrnum","pop_2017"]], on="hrrnum")
    d["lnN"]=np.log(d["N"]); d["lnpop"]=np.log(d["pop_2017"])
    r = sm.OLS(d["lnN"], sm.add_constant(d["lnpop"])).fit()
    return r.params["lnpop"], len(d), r

b_im, n_im, fit_im = ols("Internal Medicine")

# --- Cardiac surgery OLS (positives only) ---
CS = "Thoracic Surgery (Cardiothoracic Vascular Surgery)"
b_cs_ols, n_cs, fit_cs = ols(CS)

# --- Poisson ---
def poisson(spec):
    d = phys[phys.specialty==spec].groupby("hrrnum").size().rename("N").reset_index()
    d = hrr_info[["hrrnum","pop_2017"]].merge(d, on="hrrnum", how="left")
    d["N"] = d["N"].fillna(0).astype(int)
    d["lnpop"] = np.log(d["pop_2017"])
    X = sm.add_constant(d["lnpop"])
    try:
        r = sm.GLM(d["N"], X, family=sm.families.Poisson()).fit()
        return r.params["lnpop"], int(d["N"].sum()), r
    except Exception:
        return np.nan, int(d["N"].sum()), None

b_cs_pois, n_cs_total, _ = poisson(CS)
n_zero_hrr_cs = (phys[phys.specialty==CS].groupby("hrrnum").size()
                 .reindex(hrr_info["hrrnum"], fill_value=0)==0).sum()

# --- Loop over all specialties ---
specs = phys["specialty"].dropna().unique()
rows = []
for s in specs:
    d = phys[phys.specialty==s].groupby("hrrnum").size().rename("N").reset_index()
    d = hrr_info[["hrrnum","pop_2017"]].merge(d, on="hrrnum", how="left")
    d["N"] = d["N"].fillna(0).astype(int)
    if d["N"].sum() < 5: continue
    d["lnpop"] = np.log(d["pop_2017"])
    try:
        r = sm.GLM(d["N"], sm.add_constant(d["lnpop"]),
                   family=sm.families.Poisson()).fit()
        rows.append((s, r.params["lnpop"], int(d["N"].sum())))
    except Exception:
        continue
el = pd.DataFrame(rows, columns=["specialty","beta","n_total"])
el.to_csv(os.path.join(out,"elasticities.csv"), index=False)

# --- Figures ---
fig, ax = plt.subplots(figsize=(8,5))
ax.hist(el["beta"], bins=25, color="#4575b4", edgecolor="white")
ax.axvline(1, color="red", linestyle="--")
ax.set_xlabel("Population elasticity (Poisson)")
ax.set_ylabel("Number of specialties")
ax.set_title("Distribution of population elasticities across specialties")
plt.tight_layout(); plt.savefig(os.path.join(out,"elasticity_hist.pdf")); plt.close()

fig, ax = plt.subplots(figsize=(8,5))
ax.scatter(np.log(el["n_total"]), el["beta"], alpha=0.6, color="#2c7fb8")
ax.axhline(1, color="red", linestyle="--")
x = np.log(el["n_total"]); y = el["beta"]
r = sm.OLS(y, sm.add_constant(x)).fit()
xx = np.linspace(x.min(), x.max(), 100)
ax.plot(xx, r.params["const"]+r.params[x.name]*xx, "k-")
ax.set_xlabel("log(total number of physicians in specialty)")
ax.set_ylabel("Population elasticity")
ax.set_title("Population elasticity vs. specialty size")
plt.tight_layout(); plt.savefig(os.path.join(out,"elasticity_scatter.pdf")); plt.close()

b_size, se_size, r2_size = r.params[x.name], r.bse[x.name], r.rsquared

# --- Top 10 in NPPES ---
top10 = (nppes.groupby("ptax_label")["npi"].nunique()
         .sort_values(ascending=False).head(10))

results = {
  "cms_rows": 9847443, "cms_npi_all": 1032911, "cms_npi_ind": 971638,
  "cms_hcpcs": 6048, "cms_rev_mean": 92518.0, "cms_rev_median": 37162.5,
  "nppes_rows": int(len(nppes)),
  "nppes_classif": 36, "nppes_labels": 171,
  "unmatched_zip": int(unmatched),
  "n_analysis_phys": int(nphys),
  "b_im": float(b_im), "n_im_hrr": int(n_im),
  "b_cs_ols": float(b_cs_ols), "n_cs_hrr": int(n_cs),
  "n_zero_hrr_cs": int(n_zero_hrr_cs),
  "b_cs_pois": float(b_cs_pois),
  "beta_min": float(el["beta"].min()),
  "beta_max": float(el["beta"].max()),
  "beta_mean": float(el["beta"].mean()),
  "beta_median": float(el["beta"].median()),
  "n_specialties": int(len(el)),
  "scatter_slope": float(b_size),
  "scatter_se":    float(se_size),
  "scatter_r2":    float(r2_size),
  "scatter_t":     float(b_size/se_size),
  "top10_nppes":   [(s,int(n)) for s,n in top10.items()],
  "beta_min_spec": el.loc[el.beta.idxmin(),"specialty"],
  "beta_max_spec": el.loc[el.beta.idxmax(),"specialty"],
}
with open(os.path.join(out,"results.json"),"w") as f:
    json.dump(results, f, indent=2)
print(json.dumps(results, indent=2))
