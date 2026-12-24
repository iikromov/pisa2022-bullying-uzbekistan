/*
    04-compare-2024.do

    Purpose: check that the code reproduces the saved 2024 estimates.
    Inputs:  data/derived/results.dta, reference/estimates_2024.csv
    Output:  output/tables/comparison_2024.csv
*/

import delimited "${root}/reference/estimates_2024.csv", ///
    clear case(preserve) varnames(1)
isid predictor subject escs
tempfile reference
save "`reference'"

use "${data}/derived/results.dta", clear

* These two measures are new, so the 2024 file has no estimates for them
drop if (inlist(predictor, "bully_any", "bully_any_answered"))
merge 1:1 predictor subject escs using "`reference'", ///
    assert(match) nogenerate

* The saved values have four significant digits, hence the tolerance
local tolerance 0.01
generate double diff_b  = b - b_2024
generate double diff_se = se - se_2024
generate byte reproduced = ///
    (abs(diff_b) < `tolerance') & (abs(diff_se) < `tolerance')

export delimited using "${output}/tables/comparison_2024.csv", replace

tabulate reproduced
list predictor subject escs b b_2024 se se_2024 if (reproduced == 0), noobs
assert (reproduced == 1)
