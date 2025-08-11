/******************************************************************
* Estimate yearly conditional survival probability ψ_j
* from grouped life table (e.g., ages 1, 5, 10, ...)
* For model ages: 25 to 95
******************************************************************/

*--- 0) Load and clean --------------------------------------------
use "D:\Keven\Documents\桌面\Dissertation\CFPS\Life data\China life data.dta", clear
capture confirm variable age
if _rc rename 年龄 age
capture confirm variable lx
if _rc rename 尚存人数 lx
destring age lx, replace
sort age

*--- 1) Construct interval survival and annualize -----------------
gen age_next = age[_n+1]
gen gap      = age_next - age
drop if missing(age_next)                    // drop final open-ended interval
gen psi_interval = lx[_n+1] / lx
gen psi_annual   = psi_interval^(1/gap)

*--- 2) Expand to yearly steps ------------------------------------
gen _id = _n
expand gap
bysort _id: gen step = _n - 1
gen age_y = age + step
gen psi   = psi_annual                       // apply annualized ψ to each step

keep age_y psi
rename age_y age
sort age

*--- 3) Keep model ages 25–95 -------------------------------------
keep if inrange(age,25,95)
by age: keep if _n == 1                      // drop duplicates
gen j = _n

* Optional: enforce ψ = 0 at terminal age (to ensure death after last period)
replace psi = 0 if age == 95

*--- 4) Export -----------------------------------------------------
order j age psi
export delimited j age psi using ///
 "D:\Keven\Documents\桌面\Dissertation\CFPS\output\con sur prob.csv", replace
save "D:\Keven\Documents\桌面\Dissertation\CFPS\output\con sur prob.dta", replace
display as txt "Conditional survival probability ψ_j (25–95) saved."
