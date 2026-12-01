* Extract the only necessary columns from the original data file

use "./traits_hrr_combined.dta", clear
keep hrrnum hrrcity pop_2017 incpercapita
export delimited using "./hrr_info.csv", replace

use "./usps_zip_to_hrr_crosswalk.dta", clear
export delimited using "./usps_zip_to_hrr_crosswalk.csv", replace

use "NPPES_individuals.dta", clear
merge m:1 ptaxcode using "PTAXCODES_full_desc.dta"
keep if ptax_group == "Allopathic & Osteopathic Physicians"
keep npi ptaxcode ZIP_CODE pgender ptax_label 
rename (ptaxcode ptax_label) (specialty_code specialty_label)
export delimited using "./NPPES_individuals_MDDO.csv", replace