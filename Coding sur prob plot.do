/******************************************************************
* 7) Plot unconditional survival S_j for ages 25–95
******************************************************************/

*--- 7.1  Load the yearly life-table output ------------------------
clear
use "D:\Keven\Documents\桌面\Dissertation\CFPS\Life data\psi_and_S_25to95_yearly.dta", clear
* (file was created in step 6 of your previous script)

*--- 7.2  Draw the survival curve ---------------------------------
twoway line S_j age,                                           ///
       lcolor(black) lwidth(medthick)                          ///
       xlabel(25(5)95, labsize(small))                         ///
       ylabel(0(0.1)1, angle(horizontal))                      ///
       ytitle("unconditional survival probability")            ///
       legend(off)                                             ///
       xsize(6) ysize(3)                                       ///
       graphregion(color(white))

graph export "D:\Keven\Documents\桌面\Dissertation\CFPS\output\survival_curve.png", ///
       replace width(1200)
