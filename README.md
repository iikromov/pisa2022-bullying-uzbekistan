# School bullying and test scores in Uzbekistan (PISA 2022)

How do the test scores of students who are bullied compare with those of students who are not? This project uses PISA 2022 data on 7,293 fifteen-year-olds in 202 schools in Uzbekistan. It reworks the analysis behind a report I wrote at the Institute for Macroeconomic and Regional Studies (IMRS) in November 2024.

## Main result

Students who report being bullied at least a few times a month score lower in all three subjects. The gap is largest for students who gave someone money because they were threatened. There is no detectable gap for students who were made fun of.

![Score differences by type of bullying](output/figures/bullying_scores.png)

Difference in PISA points, controlling for socio-economic status (standard errors in parentheses):

<!-- results-table-start -->

| Experienced at least a few times a month | Mathematics | Reading | Science |
|---|---|---|---|
| Gave money when threatened | -58.3 (6.6) | -68.0 (6.2) | -67.7 (7.3) |
| Hit or pushed around | -41.5 (5.8) | -44.7 (6.7) | -49.3 (6.9) |
| Belongings taken or destroyed | -40.5 (5.8) | -44.9 (5.3) | -45.8 (6.1) |
| Stayed home feeling unsafe | -37.3 (4.2) | -39.8 (5.2) | -43.3 (5.5) |
| Threatened | -34.0 (4.9) | -38.1 (5.4) | -40.2 (6.1) |
| In a physical fight | -31.1 (4.3) | -31.6 (5.3) | -32.2 (5.3) |
| Left out on purpose | -22.9 (3.9) | -20.2 (4.1) | -23.2 (4.4) |
| Nasty rumours spread | -16.6 (4.2) | -12.1 (3.9) | -15.3 (4.0) |
| Made fun of | -0.8 (4.4) | -0.4 (4.3) | -4.6 (4.8) |
| Any type | -11.1 (2.7) | -10.5 (2.9) | -12.5 (3.1) |

<!-- results-table-end -->

The last row uses only students who answered all nine items. Counting any "yes" among the items a student did answer gives gaps of about 15 to 16 points.

About 19% of students report at least one type of bullying a few times a month or more.

## Method

Each row is a separate linear regression of the score on one bullying indicator and the PISA index of economic, social and cultural status (ESCS). Estimates use all ten plausible values, the student weights and the 80 replicate weights, through the Stata command [`repest`](https://ideas.repec.org/c/boc/bocode/s457918.html) (Avvisati and Keslair, 2014).

## Limitations

- **These are associations, not causal effects.** The data are a single cross-section. Low scores could lead to bullying, and school or family factors could drive both. ESCS is the only control.
- **Bullying is self-reported**, and about 10% of students skipped at least one of the nine items. Students who skipped items score much lower, so results depend on how blanks are handled.
- **The rows overlap.** Each one compares students who had that experience with all others, including those bullied in other ways.

## What changed from the 2024 report

- The report's figures averaged the estimates with and without the ESCS control. This version reports the ESCS-controlled estimates.
- In the 2024 "any bullying" measure, students with unanswered items could count as bullied but not as not bullied. These students score roughly 50 to 60 points lower in mathematics whether or not they report bullying, so the old coding overstated the gap: 18.6 points in mathematics, against 11.1 among students who answered every item.

`code/04-compare-2024.do` checks the new output against the saved 2024 estimates. All 72 coefficients and standard errors are reproduced.

## Data availability

All data come from the PISA 2022 database, which the OECD publishes for free download. The data are not included here and remain subject to the OECD's terms.

| Data file | Source | Contents | Provided |
|---|---|---|---|
| `data/raw/CY08MSP_STU_QQQ.SAV` | [`STU_QQQ_SPSS.zip`](https://webfs.oecd.org/pisa2022/STU_QQQ_SPSS.zip) (682 MB, 2.1 GB unzipped) | Student questionnaire, scores and weights | No |
| `reference/estimates_2024.csv` | Output of the 2024 analysis | Estimates used as a check | Yes |

The file was downloaded on 24 December 2026 from the OECD's [PISA 2022 database](https://www.oecd.org/en/data/datasets/pisa-2022-database.html).

The 2024 analysis started from a file merged by hand, `std+school.dta`. If that file is in `data/raw/`, the code uses it instead of the OECD file. It is not needed: every variable used here has the same values when built from the OECD file, and the estimates are the same.

## Computational requirements

- **Software:** Stata 16 or later. The results were produced with StataNow/SE 19.5.
- **User-written command:** `repest` 1.12.7, from SSC. `master.do` installs the current SSC version if `repest` is missing.
- **Time:** about 4 minutes on an Apple M4 Pro with 24 GB of memory (macOS 27.3). The regressions take most of it.
- **Storage:** about 3 GB with the OECD file.
- **Randomness:** none.

## How to reproduce the results

1. Download the zip file above and unzip it into `data/raw/`.
2. In Stata, change directory to this folder.
3. Run `do "code/master.do"`.

The run stops with an error if the data are not the expected 7,293 students, if an ID is repeated, or if the 2024 estimates are not reproduced. The log is saved in `output/logs/master.log`.

## Code and outputs

| Script | What it does | Output |
|---|---|---|
| `code/master.do` | Sets the folder paths and runs everything in order | `output/logs/master.log` |
| `code/programs/get-repest-estimate.do` | Reads an estimate and its standard error from `repest` | |
| `code/01-build.do` | Builds one row per student | `data/derived/uzb_student_school.dta` |
| `code/02-clean.do` | Creates the bullying indicators | `data/derived/analysis.dta` |
| `code/03-analysis.do` | Runs the regressions | `data/derived/results.dta` |
| `code/04-compare-2024.do` | Checks the results against the 2024 estimates | `output/tables/comparison_2024.csv` |
| `code/05-exhibits.do` | Makes the tables and the figure | `output/tables/all_estimates.csv`, `output/tables/main_results.md`, `output/figures/bullying_scores.png` |
| `code/06-update-readme.do` | Puts the results table in this README | `README.md` |

The code follows the [DIME Analytics Stata Style Guide](https://worldbank.github.io/dime-data-handbook/coding.html) and Gentzkow and Shapiro's [Code and Data for the Social Sciences](https://web.stanford.edu/~gentzkow/research/CodeAndData.xhtml).

## References

Avvisati, F. and Keslair, F. (2014). *REPEST: Stata module to run estimations with weighted replicate samples and plausible values*. Statistical Software Components, Boston College.

OECD (2023). *PISA 2022 Database*. OECD, Paris.

## Author

Ilkhom Ikromov
