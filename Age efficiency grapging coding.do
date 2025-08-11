/********************************************************************/
/*  Age-Efficiency Profile ‒ white background, black axis/text
   (sample begins at ages 25–65)                                    */
/********************************************************************/
clear all
set more off
version 16
set scheme s1color                           // white background + black axis + black text

/********************************************************************/
/* 0. CPI table                                                     */
/********************************************************************/
clear
input cyear cpi_rel2010
2010 1.0000
2012 1.0814
2014 1.1317
2016 1.1705
2018 1.2142
2020 1.2807
end
save "cpi_2010_2020.dta", replace

/********************************************************************/
/* 1. Load CFPS + CPI (only start with ages 25–65)                   */
/********************************************************************/
use "XXX", clear

* Interval [0, 36000] (including boundaries)
local lo 0
local hi 36000

count if !missing(income)
local n_all = r(N)

count if inrange(income, `lo', `hi') & !missing(income)
local n_in  = r(N)

local share = 100*`n_in'/`n_all'

* Single-line print of result (percentage + count)
display "Share of income in [" `lo' "," `hi' "] = " %6.2f `share' ///
        "% (" `n_in' "/" `n_all' ")"

keep if inrange(age,25,65)                   // keep only ages 25–65 from the start
xtset pid cyear
merge m:1 cyear using ///
      "XXX", ///
      keep(match master) nogen

gen labinc_real = income / cpi_rel2010
label var labinc_real "Real labor income (base year 2010=1)"

/********************************************************************/
/* 2. Basic cleaning                                                */
/********************************************************************/
rename pid id
drop if missing(id, labinc_real) | labinc_real<=0

ssc install winsor2, replace
winsor2 labinc_real, cuts(1 99) replace

/********************************************************************/
/* 3. Log transform and compute age-specific means                  */
/********************************************************************/
gen ln_y = log(labinc_real)

preserve
    bys age: egen mean_lny = mean(ln_y)
    keep age mean_lny
    duplicates drop
    sort age
/********************************************************************/
/* 4. Exponentiate & normalize to age 25                            */
/********************************************************************/
    gen eff = exp(mean_lny)
    quietly summarize eff if age==25, meanonly
    replace eff = eff / r(mean)
    label var eff "Age-efficiency"

    /* Local polynomial smoothing (same settings as original) */
    lpoly eff age, degree(3) bw(10) nograph gen(eff_s age_s)

/********************************************************************/
/* 5. Export values & plot                                          */
/********************************************************************/
    sort age
    export delimited age eff ///
        using "XXX", ///
        replace

    twoway line eff age, sort ///
          lwidth(medthick) lcolor(red) ///
          xtitle("age") ytitle("efficiency units") ///
          ylabel(0(0.2)2, angle(horizontal)) ///
          xlabel(25(5)65) ///                // x-axis up to 65
          title("Age-Efficiency Profile")

    graph export ///
        "XXX", ///
        replace
restore
