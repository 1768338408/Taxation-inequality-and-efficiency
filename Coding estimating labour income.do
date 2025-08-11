use "XXX", clear
xtset fid10 year 
gen ln_inc = ln(finc)   // log of financial income

xi: regress ln_inc age c.age##c.age i.provcd i.year i.gender i.job i.res xueli health
predict g, resid   // regression residuals

***

gen double g_l = L.g

gen double m1 = g^2                  // variance moment
gen double m2 = g * g_l               // lag-1 covariance moment
keep if !missing(m2)                  // ensure both moments exist
gen double m3 = g * L2.g
keep if !missing(m3)                  // ensure all three moments exist

* Equal-weight minimum distance (identity weight, one-step)
gmm ( m1 - (exp({lns2e})/(1-{rho}^2) + exp({lns2v})) ) ///
    ( m2 - ({rho}  *exp({lns2e})/(1-{rho}^2)) )        ///
    ( m3 - ({rho}^2*exp({lns2e})/(1-{rho}^2)) ),       ///
    winitial(identity) onestep
