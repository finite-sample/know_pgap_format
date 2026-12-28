# Run from the repository root. Only aggregate estimates are printed.
source("scripts/02_mturk_recode.R")
items <- c("birth", "religion", "illegal", "death", "increase",
           "science", "fraud", "mmr", "deficit")
arm <- factor(mturk$question_type, levels = c("IPS", "RW", "FSR", "14k", "24k"))
stopifnot(nrow(mturk) == 1253, !anyNA(mturk[items]),
          sum(mturk$science[arm == "RW"]) == 39,
          all(tapply(mturk$deficit, arm, sum) == c(167, 154, 129, 135, 77)),
          isTRUE(all.equal(mturk$avg, unname(rowMeans(mturk[items])))))

# The archived Stata analysis inverted the R deficit field.
old <- read.csv("data/turk/mturk-recoded.csv")
stopifnot(identical(old$ResponseId, mturk$ResponseId))
old$deficit <- !old$deficit

# Direct accuracy includes only the correct alternative, excluding DK.
# For the other eight multiple-choice items the unendorsed, non-DK
# responses are correct. "Stayed the same" is also wrong for deficit.
correct <- as.data.frame(!mturk[items])
for (prefix in c("ips", "rw", "fsr", "X14k")) {
  for (item in items) {
    response <- mturk[[paste0(prefix, "_", item)]]
    correct[grepl("^Don", response), item] <- FALSE
  }
  response <- mturk[[paste0(prefix, "_deficit")]]
  correct$deficit[response != ""] <- response[response != ""] == "Decreased"
}

# All nine items observed per respondent in the four multiple-choice arms.
# Regressing respondent means recovers the pooled interaction coefficients.
partisan <- mturk$pid %in% c("Democrat", "Republican") & arm != "24k"
republican <- as.integer(mturk$pid == "Republican")
contrast <- function(score) {
  model <- lm(score ~ republican * arm, subset = partisan)
  stopifnot(nobs(model) == 628)
  se <- sqrt(diag(sandwich::vcovHC(model, type = "HC2")))
  round(cbind(estimate = coef(model), se), 5)
}
cat("Archived Stata coding\n")
print(archived <- contrast(rowMeans(old[items])))
cat("Endorsement\n")
print(endorsement <- contrast(mturk$avg))
cat("Correct response\n")
print(accuracy <- contrast(rowMeans(correct)))
stopifnot(all(archived[c(2, 6:8), 1] == c(.35116, .02378, -.17262, -.13225)),
          all(endorsement[c(2, 6:8), 1] == c(.34028, .03342, -.15455, -.09611)),
          all(accuracy[c(2, 6:8), 1] == c(-.35116, -.02667, .12265, .12930)))
source("scripts/02b_mturk_recode_greaterthan7.R")
stopifnot(sum(mturk$deficit[arm == "24k"]) == 106)

source("scripts/03_mturk_analysis.R")
stopifnot(table_2[2, "RW-FSR"] == "0.088**",
          table_2[4, "RW-24k"] == "0.263***",
          table_2[8, "IPS-FSR"] == "0.073***",
          all.equal(as.numeric(table_2[8, "24k"]), alternate["Average", "10"]))
