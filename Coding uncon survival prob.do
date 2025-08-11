/******************************************************************
* Make yearly conditional survival ψ_j and cumulative S_j (25–95)
* when life table ages are grouped (e.g., 1,5,10,...)
******************************************************************/

*--- 0) Load & clean ------------------------------------------------
use "D:\Keven\Documents\桌面\Dissertation\CFPS\Life data\China life data.dta", clear
capture confirm variable age
if _rc rename 年龄 age
capture confirm variable lx
if _rc rename 尚存人数 lx
destring age lx, replace
sort age

*--- 1) Build interval structure -----------------------------------
gen age_next = age[_n+1]
gen gap      = age_next - age
drop if missing(age_next)                    // last open-ended row (e.g., 100+) has no next

* interval survival over the whole bin, then annualize
gen psi_interval = lx[_n+1] / lx
gen psi_annual   = psi_interval^(1/gap)

*--- 2) Expand each interval into yearly steps ---------------------
gen _id = _n                                 // keep original row id
expand gap                                   // replicate each row 'gap' times
bysort _id: gen step = _n - 1                // 0,1,2,...,gap-1 within each interval
gen age_y = age + step                       // age at the start of each one-year step
gen psi   = psi_annual                       // yearly conditional survival (from age_y to age_y+1)

keep age_y psi
rename age_y age
sort age
* Now we have ψ for every integer age a = min(age)...max(age)-1

*--- 3) Keep model ages 25–95 and index j --------------------------
keep if inrange(age,25,95)
sort age
by age: keep if _n==1                        // guard against any duplicates
gen j = _n                                   // j=1 ↔ age=25

* Optional (OLG convention): die for sure after J
replace psi = 0 if j == _N

*--- 4) Unconditional survival S_j = Π ψ_i -------------------------
gen lnS = sum(ln(psi))
gen S_j = exp(lnS)
label var S_j "unconditional survival up to age j (Π ψ_i)"
drop lnS

*--- 5) Sanity checks ----------------------------------------------
assert age == age[_n-1] + 1 if _n>1          // should now be yearly
assert inrange(psi,0,1) if !missing(psi)
assert inrange(S_j,0,1) if !missing(S_j)

*--- 6) Export ------------------------------------------------------
order j age psi S_j
export delimited j age psi S_j using ///
 "D:\Keven\Documents\桌面\Dissertation\CFPS\Life data\psi_and_S_25to95_yearly.csv", replace
save "D:\Keven\Documents\桌面\Dissertation\CFPS\Life data\psi_and_S_25to95_yearly.dta", replace
display as txt "Yearly ψ_j and S_j (ages 25–95) saved."
