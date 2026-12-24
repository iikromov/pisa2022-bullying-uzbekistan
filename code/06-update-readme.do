/*
    06-update-readme.do

    Purpose: put the current results table in the README, between its two
             marker lines, so that the README never has to be edited by hand.
    Inputs:  output/tables/main_results.md, README.md
    Output:  README.md
*/

local start_marker "<!-- results-table-start -->"
local end_marker   "<!-- results-table-end -->"

clear
set obs 1
generate strL readme = fileread("${root}/README.md")
generate strL table  = fileread("${output}/tables/main_results.md")

* Stop rather than overwrite the README if a marker is missing or repeated
foreach marker in "`start_marker'" "`end_marker'" {
    generate long n_found = ///
        (strlen(readme) - strlen(subinstr(readme, "`marker'", "", .))) ///
        / strlen("`marker'")
    assert (n_found == 1)
    drop n_found
}

generate long table_start = strpos(readme, "`start_marker'") ///
                            + strlen("`start_marker'")
generate long table_end   = strpos(readme, "`end_marker'")
assert (table_start < table_end)

generate strL updated = substr(readme, 1, table_start - 1) ///
                        + char(10) + char(10) + table + char(10) ///
                        + substr(readme, table_end, .)
generate long bytes_written = filewrite("${root}/README.md", updated, 1)
assert (bytes_written > 0)
