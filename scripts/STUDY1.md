# Study 1 scoring and replication

From the repository root, run `Rscript --vanilla scripts/check-study1.R` with **dplyr** and **sandwich** installed. The check reads the original and archived survey files. It prints aggregate results and writes the separate exploratory seven-item tables to `res/`. The checked-in data, exhibits, and manuscript are historical. The [archived scripts](https://github.com/finite-sample/know_pgap_format/tree/811042f279817d24813180f01cf768ddfdf666e1/scripts) reproduce the earlier scoring. The revised [Stata preamble](Stata/mturk/preamble.do) computes endorsement directly from the existing files. Running the Stata workflow replaces exhibits, so use a separate checkout.

Of 1,253 completed records, 986 used one of four multiple-choice formats and 267 used confidence ratings (CCD). Table 2 uses the 628 Democrats and Republicans in the four multiple-choice arms. With nine responses per person, comparing respondent averages gives the same unadjusted party-by-format contrasts as pooling the nine items with item indicators. Standard errors below use HC2 on respondent averages. They allow variances to differ across party and format cells.

| Nine-item gap, percentage points | IDA | CUD minus IDA | FSR minus IDA | IMC minus IDA |
|---|---:|---:|---:|---:|
| Archived coding, Table 2 column 3 | 35.12 | 2.38 | −17.26 | −13.23 |
| Endorsement, Republicans minus Democrats (SE) | 34.03 (3.69) | 3.34 (4.82) | −15.45 (4.81) | −9.61 (5.05) |
| Correct answers, Democrats minus Republicans (SE) | 35.12 (3.52) | 2.67 (4.65) | −12.26 (4.98) | −12.93 (5.30) |

The R output uses Republicans minus Democrats throughout. The last row reverses the signs to express both gaps in the same direction. IMC reduces the endorsement gap by 28% and the accuracy gap by 37% relative to IDA. The approximate 95% interval for the endorsement change is −19.5 to +0.3 points. The accuracy change spans −23.3 to −2.5 points.

* Endorsement counts a particular Republican-congenial answer. A “don't know” response contributes zero to both endorsement and accuracy. On the deficit question, “stayed about the same” also contributes zero to both. The earlier scripts consulted another arm's answer for this option and inverted the result, counting some nonanswers as endorsements. Nine CUD science responses also had trailing spaces.
* The [OMB fiscal-year series](https://fred.stlouisfed.org/data/FYFSD) shows a deficit of $1,077 billion in 2012 and $587 billion in 2016, the last complete fiscal year at the July 2017 survey. We therefore score “decreased” as correct and “increased” as the target endorsement. This differs from the archived appendix key. For CCD the statement says “increased,” so a rating of 10 endorses it and 0 is correct.
* The earlier plot average used seven items, omitting fraud and deficit. The revised average uses all nine. A blank CCD rating contributes zero endorsements. The alternative CCD cutoff uses the same respondents and accepts 8–10 or 0–2 according to the item's direction. The confidence plots use the standard error of each plotted gap, including the covariance between the baseline and the interaction.
* [03_mturk_analysis.R](03_mturk_analysis.R) compares seven-item endorsement rates across formats for all parties. Its file named `table_2_mturk.csv` is separate from the paper's Table 2. Each contrast now uses its own model's p-value and the same denominator as its corresponding means.
