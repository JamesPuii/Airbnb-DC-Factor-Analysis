##############################
# AirBnb Factor Analysis Project
# Programmer: James Puii
##############################


# 1. Upload the filtered data
data <- read.csv("filtered_listings.csv")


# 2. Standard error check - 10 review cutoff
# SE = s / sqrt(n): how much a listing's average score would shift
# with a different set of guest
# Worst case: guests split half 1-star, half 5-star, so s = 2
s <- 2
se_test <- c(10,20,50) #This is the review counts to compare: 10, 20, 50

se <- s/sqrt(se_test)
se


# Realistic case scenario test
# Ten ratings averaging 4.8 (eight 5s, two 4s), matching the D.C.
# average cleanliness score of 4.81
test1 <- c(5,5,5,5,5,5,5,5,4,4)
mean(test1)
sd(test1,na.rm = FALSE)
s2 <- sd(test1,na.rm = FALSE) # The realistic s, about 0.42

se2 <- s2/sqrt(se_test) # The realistic SE at 10, 20, 50 reviews

se2
se2 * 2

sd(data$review_scores_cleanliness)

# Median review
# Typical number of reviews per listing (69), to get the SE for a
# typical listing rather than one right at the cutoff
median(data$number_of_reviews)

s2/sqrt(69)


# 3. Data checks

# Checking score distribution
summary(data$review_scores_value)
summary(data$review_scores_location)
summary(data$review_scores_communication)
summary(data$review_scores_checkin)
summary(data$review_scores_cleanliness)
summary(data$review_scores_accuracy)
summary(data$review_scores_rating)

#Check for NA's
sum(is.na(data$review_scores_value))
sum(is.na(data$review_scores_location))
sum(is.na(data$review_scores_communication))
sum(is.na(data$review_scores_checkin))
sum(is.na(data$review_scores_cleanliness))
sum(is.na(data$review_scores_accuracy))
sum(is.na(data$review_scores_rating))

# Check for duplication
length(unique(data$id))


# 4. Baseline Regression 
# Overall rating on the six raw sub-scores. Tests the premise that the
# sub-scores overlap and sets a baseline for the factor regression.
# Result: adjusted R-squared 0.8866, all six coefficients significant
base <- lm(review_scores_rating ~ review_scores_accuracy + review_scores_cleanliness
           + review_scores_checkin + review_scores_communication + review_scores_location 
           + review_scores_value, data=data)
summary(base)

# Correlation test
cor_matrix <- cor(data[, c("review_scores_accuracy", "review_scores_cleanliness", 
                         "review_scores_checkin", "review_scores_communication", 
                         "review_scores_location", "review_scores_value")])
round(cor_matrix, 2)


# 5. Factor Analysis (PCA)
# Rule set before running: keep components until cumulative variance
# reaches at least 70%, using unrotated PCA.
library(psych)

pca <- principal(data[, c("review_scores_accuracy", "review_scores_cleanliness", 
                   "review_scores_checkin", "review_scores_communication", 
                   "review_scores_location", "review_scores_value")], nfactors = 6, rotate = "none")
pca

# Exact cumulative variance (output rounds it): 67.4% for one component,
# 80.1% for two, so the 70% rule keeps two factors
cumsum(pca$values) / 6

# Factor Analysis with rotation
# Two-factor varimax solution, used to name the factors and to score
pca1 <- principal(data[, c("review_scores_accuracy", "review_scores_cleanliness", 
                          "review_scores_checkin", "review_scores_communication", 
                          "review_scores_location", "review_scores_value")], nfactors = 2, rotate = "varimax")
pca1


# 6. Check at a 50-review cutoff (2,448 listings)
# Same analysis on listings with less noise; the factors should hold.

# New table 
data50 <- data[data$number_of_reviews >= 50, ]

# Unrotated PCA at 50 reviews (to count factors)
pca50 <- principal(data50[, c("review_scores_accuracy", "review_scores_cleanliness", 
                          "review_scores_checkin", "review_scores_communication", 
                          "review_scores_location", "review_scores_value")], nfactors = 6, rotate = "none")

# Rotated two-factor solution at 50 reviews (varimax is the default)
pca502 <- principal(data50[, c("review_scores_accuracy", "review_scores_cleanliness", 
                           "review_scores_checkin", "review_scores_communication", 
                           "review_scores_location", "review_scores_value")], nfactors = 2, )
pca50

nrow(data50)

pca502

# Exact cumulative variance at 50 reviews: 69.0% for one, 81.9% for two,
# so the 70% rule still keeps two factors
cumsum(pca50$values) / 6


# 7. Factor scores for each listing
# Taken from the rotated model so they match the named factors.
# Scores are standardized: mean 0, SD 1.

# Adding factor scores to data
data$host_property_quality <- pca1$scores[, 1]
data$location_factor <- pca1$scores[, 2]

# Means should be 0 
mean(data$host_property_quality)
mean(data$location_factor)

summary(data$host_property_quality)
summary(data$location_factor)


# 8. Factor regression vs. baseline
# Overall rating on the two factor scores.

fregs <- lm(review_scores_rating ~ host_property_quality + location_factor, data=data)
fregs

summary(fregs)
summary(base)


# 9. Neighborhood comparison
table(data$neighbourhood_cleansed)
sort(table(data$neighbourhood_cleansed))

# Average location factor per neighborhood
#with the lowest first
location_by_hood <- tapply(data$location_factor, data$neighbourhood_cleansed, mean)
sort(round(location_by_hood, 2))

# ANOVA: does the location factor differ by neighborhood?
# Result: adjusted R-squared 0.39, so neighborhood explains about 39%
summary(lm(location_factor ~ neighbourhood_cleansed, data = data))


# 10. Dashboard columns
# ave() returns a value for every listing, calculated within its
# neighborhood, so each result can sit in a new column.
data$hood_avg_accuracy      <- ave(data$review_scores_accuracy, data$neighbourhood_cleansed)
data$hood_avg_cleanliness   <- ave(data$review_scores_cleanliness, data$neighbourhood_cleansed)
data$hood_avg_checkin       <- ave(data$review_scores_checkin, data$neighbourhood_cleansed)
data$hood_avg_communication <- ave(data$review_scores_communication, data$neighbourhood_cleansed)
data$hood_avg_location      <- ave(data$review_scores_location, data$neighbourhood_cleansed)
data$hood_avg_value         <- ave(data$review_scores_value, data$neighbourhood_cleansed)

# Percentile within the neighborhood
pct <- function(x) (rank(x, ties.method = "min") - 1) / (length(x) - 1) * 100

data$host_pct <- ave(data$host_property_quality, data$neighbourhood_cleansed, FUN = pct)
data$location_pct <- ave(data$location_factor, data$neighbourhood_cleansed, FUN = pct)

summary(data$host_pct) 
summary(data$location_pct)

# Short labels (Listing 0001 to 4041) for the dashboard dropdown
data$listing <- paste("Listing", sprintf("%04d", seq_len(nrow(data))))

# export file to looker studio
write.csv(data, "dashboard_data1.csv", row.names = FALSE)


#11. Reshape for Looker Studio (written with Claude's help)
subs <- c(Accuracy = "accuracy", Cleanliness = "cleanliness", "Check-in" = "checkin",
          Communication = "communication", Location = "location", Value = "value")

# Build one small table per sub-score, then stack the six with rbind
long <- do.call(rbind, lapply(names(subs), function(label) {
  s <- subs[[label]]
  data.frame(
    listing       = data$listing,
    neighbourhood = data$neighbourhood_cleansed,
    hood_n        = data$hood_n,
    host_pct      = round(data$host_pct),
    location_pct  = round(data$location_pct),
    subscore      = label,
    score         = data[[paste0("review_scores_", s)]],
    hood_avg      = round(data[[paste0("hood_avg_", s)]], 2)
  )
}))

nrow(long)   # should be 24,246 (4,041 x 6)
write.csv(long, "dashboard_long.csv", row.names = FALSE)

