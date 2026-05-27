library(tidyverse)
library(dplyr)
library(janitor)
library(lmtest)

StateDemo <- read.csv("State Demographics(Sheet1).csv", 
                      header = TRUE, 
                      check.names = FALSE,
                      fileEncoding = "latin1")
#This an idea Thinking of adding a variable to define AI time period
StateDemo$ai_period <- ifelse(StateDemo$Year >= 2022, 1, 0)

#Cleaning: was having formatting issues in mine. 
StateDemo <- StateDemo %>%
  remove_empty(which = "cols") %>%
  mutate(across(-State, ~ suppressWarnings(as.numeric(gsub("[\\$,X]", "", .)))))
StateDemo_Trimmed   <- StateDemo[, sapply(StateDemo, is.numeric)]

#Model 1: Variables were choosen off of vibes basically.
StateDemo_trimNAs<- na.omit(StateDemo[, sapply(StateDemo, is.numeric)])
mod1  <- lm(`Reported Losses (IC3) in dollars` ~ Year + 
                    `15-19` + `55-59` + `60-64` + `75-84` + 
                    `Bachelor's Degree or Higher (45-64)` + 
                    `Median Earnings: Some college or associate's degree` + 
                    `Median Earnings: Bachelor's Degree` + 
                    `Median Earnings: Graduate or professional degree` + 
                    `Number of Complaints Filed by Individuals 60+(IC3)`  +
                    `Confidence/Romance: Victim Count (IC3)` + 
                    `Data Breach: Victim Count (IC3)` + `Tech Support: Victim Count (IC3)` +  
                    `Under 20: Victim Count (IC3)` +  `Identity Theft: Victim Count (IC3)` + 
                    `Medical & Perscriptions (DNC)` + `Imposters (DNC)` +
                    `Reducing Debt (DNC)` + ai_period, data = StateDemo_trimNAs)
summary(mod1)
mod2 <- step(full_model, direction = "backward", trace = 0)
summary(final_model)
# Alarms: RSE in the millions, R-square has to be inflated, cause theres no way.

dwtest(mod2)
# The residuals appear independent of one another
shapiro.test(mod2)
# Outliers: There might be specific states or years where "Reported Losses" were massive (e.g., a major data breach) that the model can't explain.
# Skewed Data: Monetary values such as the the one used as Y in the model are almost always heavily skewed ie. Cali, NY, FL, have higher population so higher fraud. 
# Non-linear relationships: The relationship between AI and fraud might require some kind of transformation.



