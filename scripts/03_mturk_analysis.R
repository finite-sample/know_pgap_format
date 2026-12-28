# Exploratory seven-item endorsement summary, separate from manuscript Table 2.
source("scripts/02_mturk_recode.R")
arms <- c("RW", "IPS", "FSR", "14k", "24k")
items <- setdiff(study1_items, c("fraud", "deficit"))
scores <- mturk[items]
scores$Average <- rowMeans(scores)
arm <- factor(mturk$question_type, levels = arms)

means <- sapply(arms, function(a) colMeans(scores[arm == a, ]))
table_2 <- data.frame(labs = c("Birth", "Religion", "Illegal", "Death",
                               "Increase", "Science", "MMR", "Average"),
                      means, check.names = FALSE)
# Use each contrast's own estimate and two-sided p-value.
for (i in 1:3) {
  reference <- relevel(arm, ref = arms[i])
  for (j in (i + 1):5) {
    label <- paste(arms[i], arms[j], sep = "-")
    table_2[[label]] <- vapply(scores, function(y) {
      fit <- coef(summary(lm(y ~ reference)))
      row <- fit[paste0("reference", arms[j]), ]
      stars <- symnum(row[4], corr = FALSE, na = FALSE,
                      cutpoints = c(0, .001, .01, .05, .1, 1),
                      symbols = c("***", "**", "*", "+", ""))
      paste0(sprintf("%.3f", -row[1]), as.character(stars))
    }, character(1))
  }
}
table_2[9, ] <- c("n", as.integer(table(arm)), rep("", 9))

ccd <- arm == "24k"
alternate <- sapply(c(10, 8, 7, 5), function(k) {
  vapply(items, function(item) {
    x <- mturk[[paste0("X24k_", item, "_", k)]][ccd]
    mean(!is.na(x) & x)
  }, numeric(1))
})
colnames(alternate) <- c("10", ">8", ">7", ">5")
alternate <- rbind(alternate, Average = colMeans(alternate))
dir.create("res", showWarnings = FALSE)
write.csv(table_2, "res/table_2_mturk.csv", row.names = FALSE)
write.csv(alternate, "res/si_table_e1_alternate_coding_mturk.csv")
