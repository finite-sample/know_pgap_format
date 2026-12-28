# Use the same sample and response key, changing only the CCD cutoff.
source("scripts/02_mturk_recode.R")
ccd <- mturk$question_type == "24k"
for (item in study1_items) {
  score <- mturk[[paste0("X24k_", item, "_7")]][ccd]
  mturk[[item]][ccd] <- !is.na(score) & score
}
mturk$avg <- rowMeans(mturk[study1_items])
