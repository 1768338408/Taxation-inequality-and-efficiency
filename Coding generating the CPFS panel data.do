use "XXX", clear
keep pid cyear qa1age countyid income qk601
rename (qa1age qk601) (age incomeb)
gen year = 2010
save 2010_.dta, replace

use "XXX", clear
keep pid cyear cfps2012_age countyid  income income_adj
rename (cfps2012_age income_adj) (age incomeb)
gen year = 2012
save 2012_.dta, replace

use "XXX", clear
keep pid cyear cfps2014_age countyid14 p_income p_wage
rename (cfps2014_age countyid14 p_income p_wage) (age countyid income incomeb)
gen year = 2014
save 2014_.dta, replace

use "XXX", clear
keep pid cyear cfps_age countyid16 income incomeb
rename (cfps_age countyid16) (age countyid)
gen year = 2016
save 2016_.dta, replace

use "XXX", clear
keep pid cyear age countyid18 income incomeb
rename countyid18 countyid
gen year = 2018
save 2018_.dta, replace

use "XXX", clear
keep pid cyear age countyid20 emp_income incomeb
rename (countyid20 emp_income) (countyid income)
gen year = 2020
save 2020_.dta, replace

* Append all yearly datasets into a single panel
use 2010_.dta, clear
append using 2012_.dta
append using 2014_.dta
append using 2016_.dta
append using 2018_.dta
append using 2020_.dta
save cfps_panel_raw.dta, replace

* Declare panel data structure
use cfps_panel_raw.dta, clear
xtset pid cyear
