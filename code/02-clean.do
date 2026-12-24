/*
    02-clean.do

    Purpose: create the bullying indicators.
    Input:   data/derived/uzb_student_school.dta
    Output:  data/derived/analysis.dta (key: CNTSTUID)
*/

use "${data}/derived/uzb_student_school.dta", clear

* The two lists are in the same order: PISA question, then indicator name
local items ///
    ST038Q03NA ST038Q04NA ST038Q05NA ST038Q06NA ST038Q07NA ///
    ST038Q08NA ST038Q09JA ST038Q10JA ST038Q11JA
local indicators ///
    b_leftout b_madefun b_threatened b_tookthings b_hit ///
    b_rumours b_fight   b_stayhome   b_gavemoney

**# Set PISA non-response codes to missing

* Codes for "no response", "invalid" etc. sit above the valid range
foreach item of local items {
    replace `item' = . if (!inlist(`item', 1, 2, 3, 4))
}
foreach index of varlist ESCS BULLIED SCHRISK {
    replace `index' = . if (`index' > 90)
}

**# Create one indicator per type of bullying

* 1 = a few times a month or more often, 0 = less often
local number_of_items : word count `items'
forvalues position = 1/`number_of_items' {
    local item      : word `position' of `items'
    local indicator : word `position' of `indicators'
    generate byte `indicator' = inlist(`item', 3, 4) if (!missing(`item'))
}

label variable b_leftout    "Left out of things on purpose"
label variable b_madefun    "Made fun of"
label variable b_threatened "Threatened"
label variable b_tookthings "Belongings taken or destroyed"
label variable b_hit        "Hit or pushed around"
label variable b_rumours    "Nasty rumours spread"
label variable b_fight      "In a physical fight at school"
label variable b_stayhome   "Stayed home feeling unsafe"
label variable b_gavemoney  "Gave money because threatened"

**# Create the measures of any bullying

egen byte n_answered = rownonmiss(`indicators')
egen byte any_yes    = rowmax(`indicators')
label variable n_answered "Number of bullying items answered"
label variable any_yes    "Any yes among the items answered"

* Main measure: only students who answered all nine items, so that a
* student with blanks cannot enter as bullied but never as not bullied
generate byte bully_any = any_yes if (n_answered == `number_of_items')
label variable bully_any ///
    "Any type, monthly or more (all nine items answered)"

* Alternative: any "yes" among the items answered, blanks ignored
generate byte bully_any_answered = any_yes
label variable bully_any_answered ///
    "Any type, monthly or more (items answered)"

* Measure in the 2024 report, kept to reproduce it
generate byte bully_any_2024 = 1 if (any_yes == 1)
replace       bully_any_2024 = 0 ///
    if (any_yes == 0) & (n_answered == `number_of_items')
label variable bully_any_2024 "Any type, monthly or more (2024 coding)"

**# Describe the measures and the unanswered items

* Weighted share of students bullied, quoted in the README
mean bully_any [pweight = w_fstuwt]

tabulate n_answered, missing
tabulate bully_any bully_any_2024, missing

* Students who skipped items score far lower whether or not they report
* bullying, which is why the treatment of blanks matters
generate byte complete = (n_answered == `number_of_items')
label variable complete "Answered all nine bullying items"
tabulate complete any_yes
mean PV1MATH [pweight = w_fstuwt], over(complete any_yes)

**# Save

compress
isid CNTSTUID
save "${data}/derived/analysis.dta", replace
