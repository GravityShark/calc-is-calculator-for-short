use("agricolae", "HSD.test")
use("car", "leveneTest")
use("effectsize", "eta_squared")
use("lubridate", "ms")
library(dplyr)
library(ggplot2)

alpha <- 0.05
ci <- 0.95
data <- c("data.csv")
#data <- c("data.csv", "incomplete.csv")

# Read csv, combine and turn the type strings into factors and time strings into numerics
tbl <- do.call(rbind, lapply(data, read.csv))
tbl$Type <- as.factor(tbl$Type)
tbl$Time <- as.numeric(ms(tbl$Time))

# Density plots with semi-transparent fill and a mean line
mu <- tbl %>%
  group_by(Type) %>%
  summarise(grp.mean = mean(Time))

plot(ggplot(tbl, aes(x=Time, fill=Type)) + 
  geom_density(alpha=1/n_distinct(tbl$Type)) + 
  scale_x_continuous(breaks=seq(min(tbl$Time, na.rm = TRUE),max(tbl$Time, na.rm = TRUE),0.2)) + 
  geom_vline(data=mu, aes(xintercept=grp.mean, color=Type),
             linetype="dashed"))

# Descriptive Table
cat("Descriptives\n")
print(tbl %>%
  group_by(Type) %>%
  summarise(
    N = length(Time),
    `Mean ± SD` = sprintf("%.3f ± %.3f",
                          mean(Time),
                          sd(Time)),
    Median = sprintf("%.3f", median(Time))
  ))

# Check for homogenous variance
cat("\nVariance\n")
variance <- leveneTest(Time ~ Type, tbl)
cat(sprintf("F: %g  Pr(>F): %g  PASS: %s\n",
            variance$`F value`[[1]],
            variance$`Pr(>F)`[[1]],
            ifelse(variance$`Pr(>F)`[[1]] > alpha, "TRUE", "FALSE")))
if (variance$`Pr(>F)`[[1]] < alpha) {
  stop(sprintf("Failed Levene's test under alpha = %g\n", alpha))
}

# Check for normality
cat("\nNormality\n")
norm_list <- lapply(split(tbl$Time, tbl$Type), shapiro.test)
for (i in names(norm_list)) { 
  norm <- norm_list[[i]]
  cat(sprintf("%-15s  W: %.5f  p: %.5f  PASS: %s\n",
              i,
              norm$statistic,
              norm$p.value,
              ifelse(norm$p.value > alpha, "TRUE", "FALSE"))) 
  if (norm$p.value < alpha) {
    stop(sprintf("Failed Shapiro-Wilk test under alpha = %g\n", alpha))
  }
  }

# Do Fisher's ANOVA with Tukey's HSD
# This assumes:
# - Equal variance
# - Normality of all the data
# - Equal sample sizes (because it gets really complex if it isn't)
# This is why its important to check if the checks above are met
cat("\nANOVA\n")

model <- aov(Time ~ Type, data = tbl)
print(summary(model))

cat("\nHSD\n")
hsd_pairs <- HSD.test(model, "Type", alpha=alpha,group=FALSE)
hsd_groups <- HSD.test(model, "Type", alpha=alpha,group=TRUE)
print(hsd_pairs$comparison)
print(hsd_groups$group)
plot(hsd_groups,las=1)

# Effect Size
cat("\nEffect Size\n")
print(eta_squared(model, ci = ci))
# Interpretation:
# - values less than 0.01 are negligible
# - 0.01 to 0.06 are small
# - 0.06 to 0.14 are medium
# - and values above 0.14 are considered large.