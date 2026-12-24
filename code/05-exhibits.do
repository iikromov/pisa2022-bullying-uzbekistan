/*
    05-exhibits.do

    Purpose: export all estimates, the main results table and the figure.
    Input:   data/derived/results.dta
    Outputs: output/tables/all_estimates.csv
             output/tables/main_results.md
             output/figures/bullying_scores.png
*/

use "${data}/derived/results.dta", clear

**# All estimates

generate double p    = 2 * normal(-abs(b / se))
generate double low  = b - invnormal(0.975) * se
generate double high = b + invnormal(0.975) * se

export delimited using "${output}/tables/all_estimates.csv", replace

**# Select and label the main results

* Every type is kept, including those with no detectable association
generate byte is_item = (substr(predictor, 1, 2) == "b_")
keep if (escs == 1) & ((is_item == 1) | (predictor == "bully_any"))

generate str40 label = ""
replace label = "Any type"            if (predictor == "bully_any")
replace label = "Left out on purpose" if (predictor == "b_leftout")
replace label = "Made fun of"         if (predictor == "b_madefun")
replace label = "Threatened"          if (predictor == "b_threatened")
replace label = "Belongings taken or destroyed" ///
                                      if (predictor == "b_tookthings")
replace label = "Hit or pushed around" ///
                                      if (predictor == "b_hit")
replace label = "Nasty rumours spread" ///
                                      if (predictor == "b_rumours")
replace label = "In a physical fight" if (predictor == "b_fight")
replace label = "Stayed home feeling unsafe" ///
                                      if (predictor == "b_stayhome")
replace label = "Gave money when threatened" ///
                                      if (predictor == "b_gavemoney")
assert (label != "")

* Same order in the table and in each panel: by the mathematics estimate
generate double math_b = b if (subject == "MATH")
bysort predictor (math_b): replace math_b = math_b[1]
egen order = group(math_b predictor)

**# Main results table

* Markdown, so that 06-update-readme.do can place it in the README
preserve
    generate str cell = ///
        strtrim(string(b, "%9.1f")) + " (" + strtrim(string(se, "%9.1f")) + ")"
    keep predictor is_item label order subject cell
    reshape wide cell, i(predictor) j(subject) string
    gsort -is_item order            // "Any type" goes last

    tempname table
    file open `table' using "${output}/tables/main_results.md", ///
        write text replace
    file write `table' ///
        "| Experienced at least a few times a month " ///
        "| Mathematics | Reading | Science |" _newline ///
        "|---|---|---|---|" _newline
    forvalues row = 1/`=_N' {
        file write `table' "| " (label[`row']) " | " (cellMATH[`row']) ///
            " | " (cellREAD[`row']) " | " (cellSCIE[`row']) " |" _newline
    }
    file close `table'
restore

**# Figure

levelsof order, local(positions)
foreach position of local positions {
    levelsof label if (order == `position'), local(label_text) clean
    label define order `position' "`label_text'", add
}
label values order order

generate byte panel = 1 if (subject == "MATH")
replace       panel = 2 if (subject == "READ")
replace       panel = 3 if (subject == "SCIE")
label define  panel 1 "Mathematics" 2 "Reading" 3 "Science"
label values  panel panel

local figure_note "PISA 2022, Uzbekistan. Controls for ESCS."
local figure_note "`figure_note' 95% confidence intervals."

twoway (rcap low high order, horizontal lcolor(navy))        ///
       (scatter order b, msymbol(O) mcolor(navy)),           ///
    by(panel, rows(1) legend(off) note("`figure_note'")      ///
       graphregion(color(white)))                            ///
    ylabel(1/10, valuelabel angle(0) labsize(small) nogrid)  ///
    xline(0, lcolor(gs8))                                    ///
    ytitle("") xtitle("Difference in PISA score points")
graph export "${output}/figures/bullying_scores.png", width(2400) replace
