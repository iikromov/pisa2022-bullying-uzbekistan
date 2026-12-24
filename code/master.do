/*
    master.do

    Purpose: run the whole project, from raw data to tables and figure.
    Inputs:  data/raw/ (see README.md for how to obtain the data)
    Outputs: data/derived/, output/, and the results table in README.md

    To run: in Stata, cd to the repository folder, then
            do "code/master.do"
*/

**# Settings

version 16
clear all
set more off
set varabbrev off

**# Folder paths

* The root is the folder Stata is in, so no path needs editing by hand
capture confirm file "code/master.do"
if (_rc != 0) {
    display as error "Change directory to the repository root first."
    exit 601
}

global root   "`c(pwd)'"
global code   "${root}/code"
global data   "${root}/data"
global output "${root}/output"

**# User-written commands

capture which repest
if (_rc != 0) {
    ssc install repest
}

**# Run the project

capture log close _all
log using "${output}/logs/master.log", replace text name(master)

* Record the software versions behind these results
about
which repest

do "${code}/programs/get-repest-estimate.do"

do "${code}/01-build.do"
do "${code}/02-clean.do"
do "${code}/03-analysis.do"         // Slow: about three minutes
do "${code}/04-compare-2024.do"
do "${code}/05-exhibits.do"
do "${code}/06-update-readme.do"

log close master
