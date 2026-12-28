## A Measurement Gap? Effect of Survey Instrument and Scoring on the Partisan Knowledge Gap

This repository contains data, code, and manuscript source for the paper "_A Measurement Gap? Effect of Survey Instrument and Scoring on the Partisan Knowledge Gap_". The code for this paper is written in R and Stata (Python sparingly). The manuscript in pdf is compiled using LaTeX. The manuscript and the key results can be reproduced either by running the scripts directly or using the makefiles `make` utilities. 

(Lucas Shen, Gaurav Sood, Daniel Weitzel, A Measurement Gap? Effect of Survey Instrument and Scoring on the Partisan Knowledge Gap, Public Opinion Quarterly, 2025;, nfaf044, https://doi.org/10.1093/poq/nfaf044)

Archived replication data: [Harvard Dataverse](https://doi.org/10.7910/DVN/KNN0GL).


<p align="center">
  <img width="100%" src="figs/partisan-gap-by-item-arm.png">
</p>

### Reproduce Study 2 (Tables 3–5)

The [published article](https://doi.org/10.1093/poq/nfaf044) reports how survey wording changes the Democratic minus Republican gap in the share answering correctly. Run these commands from the repository root in a Python environment with pandas and statsmodels. The replication uses only the two survey files in this repository.

```sh
python3 -m pip install pandas statsmodels
make check-study2
make study2
make ms
```

`make check-study2` refits the eight published models, checks the TeX tables and tests the Texas news-source comparison. `make study2` regenerates the fragments and comparison CSV. `make ms` compiles the [local author draft](ms/partisan_gap.pdf) from the saved exhibits with `latexmk` and pdfLaTeX. The [Python replication](scripts/py/study2.py) follows the [YouGov](scripts/Stata/survey-exp/reg-table.do) and [Texas Lyceum](scripts/Stata/tx-lyceum/reg-table.do) Stata models, including HC3 standard errors and two-sided t tests.

| Published table | Question | Scored correct | Reference wording | Partisans | With controls |
|---|---|---|---|---:|---:|
| [3](tabs/yougov-reg-table-fragment.tex) | YouGov unemployment and deficit | Gone down | Republican cue | 2,104 | 2,066 |
| [4](tabs/texas-unemp-reg-table-fragment.tex) | Texas unemployment | Gone down | Republican cue | 758 | 752 |
| [5](tabs/texas-fedtax-reg-table-fragment.tex) | Texas federal taxes | Remained the same | No cue | 758 | 752 |

The survey sizes in the article’s Study 2 design paragraph differ from the archived inputs. The [YouGov codebook](data/survey_exp/STAN0053_CODEBOOK.pdf) lists 2,500 records collected July 10–25, 2012. Both groups in the file received the questions. Of the 2,104 partisans, 1,688 come from the 2,000-person treatment group and 416 from the 500-person control group. The Texas file has 1,198 rows. We use its lowercase `pid` field and retain 325 Democrats and 433 Republicans. The table sample sizes match the published results. The models are unweighted and score skipped answers as incorrect.

For Table 5, the gap is 9.8 percentage points under neutral wording and 21.0 with the Obama cue. The difference is 11.2 points (SE 8.8, p = .202). Adding the guessing prompt gives a change of −5.8 points relative to neutral wording (SE 8.6, p = .499).

### Texas news sources

In the adjusted models for Tables 4 and 5, the [Stata code](scripts/Stata/tx-lyceum/preamble.do) treats the primary news source as a single numeric control. The Texas questionnaire assigns 1 to daily newspapers, 7 to the internet and 10 to “don’t know/refused.” These numbers label categories. Swapping the numbers for newspapers and the internet changes the published model’s estimates.

The [sensitivity check](tabs/texas-news-sensitivity.csv) uses separate indicators for the sources, including “other” and “don’t know/refused,” with the same 752 respondents. The adjusted change in the accuracy gap for the Obama tax cue moves from 13.30 to 14.57 percentage points (SE 9.38, p = .121). With the guessing prompt it moves from −3.67 to −3.38 points (SE 9.14, p = .712). The published results remain in the tables.

### Manuscript preparation

The local draft predates the journal version. The optional [Overleaf submodule](https://github.com/LSYS/overleaf-partisan-gap) requires separate access. Collaborators can run `git submodule update --init overleaf-partisan-gap` from the repository root. `make update` copies the local tables and figures into that working tree, overwriting files with the same names.

### Output of scripts
See [here](tabs/) for the tables (TeX) and [here](figs/) for the figures (pdf, png).

### Key data
* [Study 1 (MTurk sample 1)](data/turk/mturk-recoded.csv)
* [Study 2 (YouGov)](data/survey_exp/selex.csv)
* [Study 2 (Texas Lyceum)](data/tx_lyceum/Texas%20Lyceum%202012%20Data.dta)
* [Study 3 (MTurk sample 2)](data/mturk_hk/mturk_hk_relative_scoring_MC.csv)

### Scripts organization and replication
All scripts (R, Stata, Python) are in [`scripts/`](./scripts). The scripts to prepare the raw data for downstream analyses are mainly in R. See for example the [R script](scripts/02_mturk_recode.R) to output the data required for Study 1 (MTurk sample 1) analyses. See [here](#key-data) for key data files. 

The Stata scripts are in `scripts/Stata/`. Each of the four samples has its own subfolder with the relevant `do` files. But the master `do` file is always [`partisan-gaps.do`](./scripts/Stata/partisan-gaps.do). An `ado/` folder stores some of the custom Stata programs used in the scripts. The `makefile` in the `scripts/Stata/` provides a recipe to make the Stata output.

Structure of `scripts/Stata/` folder
<details open><summary><b>Collapse/expand</b></summary><p>

  ```
  .
  ├── ado
  │  ├── setup.ado
  │  ├── storespecs.ado
  │  ├── tictoc.ado
  │  └── txt2macro.ado
  ├── mturk
  │  ├── balance-tests.do
  │  ├── barplot.do
  │  ├── confidence-scoring-barplots.do
  │  ├── confidence-scoring-reg-tables.do
  │  ├── fig-partisan-gap-imc-24k-greaterthan7.do
  │  ├── fig-partisan-gap-imc-24k.do
  │  ├── fig-partisan-gap-ips-24k.do
  │  ├── fig-partisan-gap-mc-24k.do
  │  ├── fig-partisan-gap.do
  │  ├── preamble.do
  │  └── reg-table.do
  ├── mturk_hk
  │  ├── barplots.do
  │  ├── fig-partisan-gap.do
  │  └── reg_table.do
  ├── survey-exp
  │  ├── deficit-barplots.do
  │  ├── preamble.do
  │  ├── reg-table.do
  │  └── unemp-barplots.do
  ├── tx-lyceum
  │  ├── preamble.do
  │  ├── reg-table.do
  │  └── unemp-barplot.do
  ├── Makefile
  ├── partisan-gaps-log.txt
  ├── partisan-gaps.do
  ├── README.md
  └── stata-requirements.txt
  ```
</p></details><p></p>

The `scripts/Stata/partisan-gaps.do` do file is the master `do` file to generate the [tables](./tabs) and [figures](./figs/). In addition to (i) reproducing the key tables and figures, the `partisan-gaps.do` master file also (ii) takes care of handling requirements using the Stata SSC packages enumerated in the [`stata-requirements.txt`](scripts/Stata/stata-requirements.txt) file and the [`setup.ado`](scripts/Stata/ado/setup.ado) file, (iii) times the runtime of the script, and (iv) log the output to the [`partisan-gaps-log.txt`](./scripts/Stata/partisan-gaps-log.txt) log file.

To `make` the Stata output, `cd` to `scripts/Stata/` and type `make all`. The path to the Stata executable is defined in the `STATA_PATH` variable in the [`makefile`](./scripts/Stata/Makefile). Change the path as required. Alternatively, run `partisan-gaps.do` from Stata to generate all output. The path to the project is defined in [`global rootdir D:/partisan-gaps`](https://github.com/finite-sample/know_pgap_format/blob/6087c4bcb5feac94057bdbe6dd5f6fdffd0249f2/scripts/Stata/partisan-gaps.do#L11) in the preamble. Change this as required. Making all the Stata output should take not much longer than a couple of minutes.

The Jupyter notebooks produce the covariate balance tests for Study 1 (MTurk sample 1) and inspect the data. These are in `scripts/py/`. The `makefile` in the path runs both notebooks and outputs the balance tests figures with `make all` (relies on the [`runpynb`](https://github.com/lsys/runpynb) and the [`forestplot`](https://github.com/lsys/forestplot) utilities). Making the Python output should take only a minute or so.

The total time to `make` all output should take only a few minutes.

### Software requirements
Most of the code uses [R](https://www.r-project.org/) and [Stata](https://www.stata.com/). Stata code was tested using Stata 13 and Stata 17. Python code is used sparingly from Jupyter notebooks. These can be run from the command line using the `runpynb` utility (without initiating Jupyter notebooks JupyterLab). The manuscript is compiled in `LaTeX` and from `makefiles` using `latexmk`. Some recipes are provided for convenience in the `makefiles` using [GNU Make](https://www.gnu.org/software/make/). Makefiles come with quick help by typing `make` or `make help`. 

### Authors

Lucas Shen, Gaurav Sood, and Daniel Weitzel


```tex
@article{10.1093/poq/nfaf044,
    author = {Shen, Lucas and Sood, Gaurav and Weitzel, Daniel},
    title = {A Measurement Gap? Effect of Survey Instrument and Scoring on the Partisan Knowledge Gap},
    journal = {Public Opinion Quarterly},
    pages = {nfaf044},
    year = {2025},
    month = {11},
    abstract = {Research suggests that partisan gaps in political knowledge with partisan implications are wide and widespread in the United States. Using a series of experiments, we estimate the extent to which the partisan gaps in commercial surveys reflect differences in confidently held beliefs rather than motivated guessing. Knowledge items on commercial surveys often have guessing-encouraging features. Removing such features yields scales with greater reliability and higher criterion validity. More substantively, partisan gaps on scales without these “inflationary” features are roughly 40 percent smaller. Thus, contrary to some prior research, which finds that the upward bias is explained by the knowledgeable deliberately marking the wrong answer (partisan cheerleading), our data suggest that partisan gaps on commercial surveys in the United States are strongly upwardly biased by motivated guessing by the ignorant. Relatedly, we also find that partisans know less than what toplines of commercial polls suggest.},
    issn = {1537-5331},
    doi = {10.1093/poq/nfaf044},
    url = {https://doi.org/10.1093/poq/nfaf044},
    eprint = {https://academic.oup.com/poq/advance-article-pdf/doi/10.1093/poq/nfaf044/65472284/nfaf044.pdf},
}
```

<!-- adjacent:start -->

## 🔗 Adjacent Repositories

- [finite-sample/know_pgap_review](https://github.com/finite-sample/know_pgap_review) — Replication Materials For "A Gap in Our Understanding? Reconsidering the Evidence for Partisan Knowledge Gaps"
- [finite-sample/know_gains](https://github.com/finite-sample/know_gains) — Measuring Learning in Informative Processes \(Luskin, Helfer, Sood\)
- [finite-sample/know_hidden](https://github.com/finite-sample/know_hidden) — Mis-measuring Political Knowledge? Do People Know More—or Even Less—about Politics than Commonly Thought?
- [finite-sample/know_pgap_cues](https://github.com/finite-sample/know_pgap_cues) — Partisan cues and evaluations of the same economic information \(Roush and Sood\)
- [finite-sample/know_casablanca](https://github.com/finite-sample/know_casablanca) — The Waters of Casablanca: On Political Misinformation \(Luskin and Sood\). Data, code, and manuscript.

_Powered by [Adjacent](https://github.com/gojiplus/adjacent)_

<!-- adjacent:end -->
