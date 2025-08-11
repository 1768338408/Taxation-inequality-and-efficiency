***************************************************************
* Estimate Labor Earnings Gini by Year using "income"
***************************************************************

* Step 1: Load data
use "D:\Keven\Documents\桌面\Dissertation\CFPS\cfps_panel_raw.dta", clear

* Step 2: Keep working-age population (e.g., 25-95 years old)
gen valid_age = age >= 25 & age <= 95
keep if valid_age

* Step 3: Drop missing or zero/negative income values
drop if missing(income) | income <= 0

* Step 4: Install Gini command if needed
cap which ineqdeco
if _rc ssc install ineqdeco

* Step 5: Get all available years
levelsof cyear, local(years)

* Step 6: Create postfile to collect results
tempname handle
tempfile gini_output
postfile `handle' int year double gini using `gini_output', replace

* Step 7: Loop through each year to calculate Gini
foreach y of local years {
    preserve
        keep if cyear == `y'
        quietly ineqdeco income
        post `handle' (`y') (r(gini))
    restore
}

postclose `handle'

* Step 8: Load and display the results
use `gini_output', clear
list, sep(0)

* Optional: Save results to Excel
* export excel using "gini_by_year.xlsx", firstrow(variables) replace
