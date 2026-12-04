# WEEK 10 ANOVA REVIEW: HOSPITAL SATISFACTION BY SELF-RATED HEALTH ----

# LOAD PACKAGES ----

# load R packages
library(ggplot2)
library(performance)
library(psych)
library(rstatix)
library(summarytools)

# READ DATA ----

# github url for raw data
filepath <- 'https://raw.githubusercontent.com/craigenders/psych250a/main/data/HospitalSatisfaction.csv'

# create data frame called HospSat from github data
HospSat <- read.csv(filepath, stringsAsFactors = T)

# CONVERT CATEGORICAL VARIABLE TO FACTOR ----

# convert health from 1-5 codes to a factor with descriptive labels, combining very good (4) and excellent (5) (run once after reading the data)
HospSat$health <- factor(HospSat$health, levels = c(1, 2, 3, 4, 5), 
                         labels = c("Poor", "Fair", "Good", "Very Good/Excellent", "Very Good/Excellent"))

# INSPECT DATA ----

# summarize entire data frame (summarytools package)
dfSummary(HospSat[,c('health','hospitalrating')])

# DESCRIPTIVE STATISTICS AND 95% CONFIDENCE INTERVALS BY GROUP ----

# descriptive statistics separately by group (psych package)
describeBy(hospitalrating ~ health, data = HospSat)

# means and 95% confidence interval error bars by group (ggplot2 package)
ggplot(data = HospSat, aes(x = health, y = hospitalrating, group = 1)) +
  stat_summary(fun = mean, geom = 'line') +
  stat_summary(fun = mean, geom = 'point', size = 3) +
  stat_summary(fun.data = mean_cl_normal, geom = 'pointrange')

# ANOVA ANALYSIS (ASSUMES GROUPS HAVE IDENTICAL VARIATION) ----

# anova table with classic f statistic (base R)
anovaresults <- aov(hospitalrating ~ health, data = HospSat) 
summary(anovaresults)

# CENTRAL F DISTRIBUTION AND CRITICAL VALUE ----

# degrees of freedom from the anova (numerator = number of groups - 1, denominator = residual df)
df1 <- nlevels(HospSat$health) - 1
df2 <- df.residual(anovaresults)

# critical value for a .05 significance test (base R)
fcrit <- qf(.95, df1, df2)
fcrit

# central F distribution with a vertical line at the critical value (ggplot2 package)
ggplot(data.frame(x = c(0, 6)), aes(x = x)) +
  stat_function(fun = df, args = list(df1 = df1, df2 = df2), n = 500, linewidth = 1) +
  geom_vline(xintercept = fcrit, linetype = 'dashed') +
  annotate('text', x = fcrit, y = Inf, label = paste('critical F =', round(fcrit, 2)), hjust = -.1, vjust = 2) +
  labs(x = paste0('F(', df1, ', ', df2, ')'), y = 'density')

# SENSITIVITY CHECK: F TEST (ALLOWS GROUP-SPECIFIC VARIATION) ----

# welch's f statistic for heterogeneous variation (base R)
oneway.test(hospitalrating ~ health, data = HospSat)

# R-SQUARE (PROPORTION VARIANCE EXPLAINED) EFFECT SIZE ----

# r-square effect size (performance package)
r2(anovaresults)

# PAIRWISE COMPARISONS (TUKEY TESTS) ----

# pairwise Tukey mean comparisons (base R)
TukeyHSD(anovaresults)

# PAIRWISE STANDARDIZED MEAN DIFFERENCE EFFECT SIZES ----

# standardized mean difference effect size for all comparisons (rstatix package)
cohens_d(hospitalrating ~ health, data = HospSat) 
