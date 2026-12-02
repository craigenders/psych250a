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

# convert education from 1-4 codes to a factor with descriptive labels (run once after reading the data)
HospSat$education <- factor(HospSat$education, levels = c(1, 2, 3, 4), 
                            labels = c("Less Than High School", "High School/GED", "Some College", "College Graduate"))

# INSPECT DATA ----

# summarize entire data frame (summarytools package)
dfSummary(HospSat[,c('education','hospitalrating')])

# DESCRIPTIVE STATISTICS AND 95% CONFIDENCE INTERVALS BY GROUP ----

# descriptive statistics separately by group (psych package)
describeBy(hospitalrating ~ education, data = HospSat)

# means and 95% confidence interval error bars by group (ggplot2 package)
ggplot(data = HospSat, aes(x = education, y = hospitalrating, group = 1)) +
  stat_summary(fun = mean, geom = 'line') +
  stat_summary(fun = mean, geom = 'point', size = 3) +
  stat_summary(fun.data = mean_cl_normal, geom = 'pointrange')

# ANOVA ANALYSIS (ASSUMES GROUPS HAVE IDENTICAL VARIATION) ----

# anova table with classic f statistic (base R)
anovaresults <- aov(hospitalrating ~ education, data = HospSat) 
summary(anovaresults)

# SENSITIVITY CHECK: F TEST (ALLOWS GROUP-SPECIFIC VARIATION) ----

# welch's f statistic for heterogeneous variation (base R)
oneway.test(hospitalrating ~ education, data = HospSat)

# R-SQUARE (PROPORTION VARIANCE EXPLAINED) EFFECT SIZE ----

# r-square effect size (performance package)
r2(anovaresults)

# PAIRWISE COMPARISONS (TUKEY TESTS) ----

# pairwise Tukey mean comparisons (base R)
TukeyHSD(anovaresults)

# PAIRWISE STANDARDIZED MEAN DIFFERENCE EFFECT SIZES ----

# standardized mean difference effect size for all comparisons (rstatix package)
cohens_d(hospitalrating ~ education, data = HospSat) 
