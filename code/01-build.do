/*
    01-build.do

    Purpose: make one row per student in Uzbekistan, with the variables used.
    Inputs:  data/raw/std+school.dta (the 2024 merged file) if it exists;
             otherwise the OECD file data/raw/CY08MSP_STU_QQQ.SAV
    Output:  data/derived/uzb_student_school.dta (key: CNTSTUID)
*/

local merged_file  "${data}/raw/std+school.dta"
local student_file "${data}/raw/CY08MSP_STU_QQQ.SAV"

local bullying_items ///
    ST038Q03NA ST038Q04NA ST038Q05NA ST038Q06NA ST038Q07NA ///
    ST038Q08NA ST038Q09JA ST038Q10JA ST038Q11JA

local plausible_values
forvalues draw = 1/10 {
    local plausible_values ///
        `plausible_values' PV`draw'MATH PV`draw'READ PV`draw'SCIE
}

local replicate_weights
forvalues replicate = 1/80 {
    local replicate_weights `replicate_weights' W_FSTURWT`replicate'
}

**# Load the data

capture confirm file "`merged_file'"
if (_rc == 0) {
    use "`merged_file'", clear
}
else {
    import spss CNT CNTSCHID CNTSTUID ESCS BULLIED SCHRISK ///
        `bullying_items' W_FSTUWT `replicate_weights' `plausible_values'   ///
        using "`student_file'", clear
    keep if (CNT == "UZB")

    * repest looks for country, school and weight variables in lower case
    rename (CNT CNTSCHID W_FSTUWT `replicate_weights'), lower
}

**# Keep and check the variables used

local replicate_weights = lower("`replicate_weights'")
local numeric_variables ///
    cntschid CNTSTUID ESCS BULLIED SCHRISK `bullying_items' ///
    w_fstuwt `replicate_weights' `plausible_values'
confirm string variable cnt
confirm numeric variable `numeric_variables'
keep cnt `numeric_variables'

isid CNTSTUID
assert (cnt == "UZB")
assert (_N == 7293)     // Number of students in the 2024 report

save "${data}/derived/uzb_student_school.dta", replace
