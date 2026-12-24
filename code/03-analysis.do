/*
    03-analysis.do

    Purpose: regress each score on each bullying measure, with and without
             the socio-economic control, using the PISA weights and all ten
             plausible values.
    Input:   data/derived/analysis.dta
    Output:  data/derived/results.dta (key: predictor subject escs)
*/

use "${data}/derived/analysis.dta", clear

local predictors ///
    SCHRISK BULLIED bully_any bully_any_answered bully_any_2024 ///
    b_leftout b_madefun b_threatened b_tookthings b_hit         ///
    b_rumours b_fight b_stayhome b_gavemoney

tempname results
postfile `results'                                    ///
    str20 predictor str4 subject byte escs            ///
    double(b se) long n                               ///
    using "${data}/derived/results.dta", replace

foreach predictor of local predictors {
    foreach subject in MATH READ SCIE {
        foreach has_control in 0 1 {

            if (`has_control' == 1) {
                local control "ESCS"
            }
            else {
                local control ""
            }

            * Students with every variable in this regression
            egen byte n_missing = ///
                rowmiss(`predictor' PV1`subject' `control')
            count if (n_missing == 0)
            local n_students = r(N)
            drop n_missing

            * PISA2015 is repest's name for the design used since 2015
            repest PISA2015, ///
                estimate(stata: reg PV@`subject' `predictor' `control')

            get_repest_estimate `predictor'
            post `results' ("`predictor'") ("`subject'") (`has_control') ///
                (r(estimate)) (r(std_error)) (`n_students')
        } // End control loop
    } // End subject loop
} // End predictor loop
postclose `results'

use "${data}/derived/results.dta", clear
isid predictor subject escs
assert (!missing(b, se, n))
