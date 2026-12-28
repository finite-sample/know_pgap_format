global arms		RW IPS FSR 14k 24k

rename v1 id
label var id "Participant ID"

*------------------------------------------------------------------------------
*** Response for the 9 items
global items 	birth religion illegal death increase science fraud mmr deficit
label define itemResponseLabel 1 "Endorsed" 0 "Not endorsed"
foreach var of varlist $items {
    tempvar raw
    rename `var' `raw'
    assert inlist(`raw', "TRUE", "FALSE", "NA")
    gen byte `var' = (`raw' == "TRUE")
    label variable `var' "Endorsed the Republican-congenial response"
    label values `var' itemResponseLabel
}

* The archived indicators miss trailing spaces and count some DK
* responses as increased deficits after inversion.
replace science = 1 if question_type == "RW" & ///
    trim(rw_science) == "Most climate scientists believe that global warming is not occurring"
replace deficit = (ips_deficit == "Increased") if question_type == "IPS"
replace deficit = (rw_deficit == "Increased") if question_type == "RW"
replace deficit = (fsr_deficit == "Increased") if question_type == "FSR"
replace deficit = (x14k_deficit == "Increased") if question_type == "14k"
replace deficit = (x24k_deficit == "10") if question_type == "24k"

* The archived avg uses seven items and excludes unanswered ratings.
drop avg
egen double avg = rowmean($items)
label variable avg "Share of nine target responses endorsed"

*------------------------------------------------------------------------------
*** pid
rename pid pid_str
drop if pid_str =="Something else"

label define pidLabel 1 "Democrat" 2 "Independent" 3 "Republican"
encode pid_str, gen(pid) label(pidLabel)

fvset base 2 pid // permanently set Independent as base

gen rep = (pid_str=="Republican") if !missing(pid_str)


*------------------------------------------------------------------------------
*** Demo
rename gender gender_str
label define genderLabel 0 "Male" 1 "Female"
encode gender_str, gen(female) label(genderLabel)

foreach demo in educ hisla race {
	rename `demo' `demo'_str
	encode `demo'_str, gen(`demo')
}

gen asian = strmatch(race_str, "Asian*")
gen black = strmatch(race_str, "Black*")
gen white = strmatch(race_str, "White*")
gen others = (race_str== ///
	"American Indian or Alaska Native") ///
	| (race_str=="Native Hawaiian or Pacific Islander") ///
	| (race_str=="Other") 
assert 1 == (asian + black + others + white)
global races asian black white others
global demo age i.female i.educ i.hisla $races

*------------------------------------------------------------------------------
*** Survey types
label define study1_arm 1 "14k" 2 "24k" 3 "FSR" 4 "IPS" 5 "RW"
encode question_type, gen(survey) label(study1_arm) noextend
fvset base 4 survey // permanently set IPS (IDA) as base
