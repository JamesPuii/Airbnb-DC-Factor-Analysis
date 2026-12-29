create table filtered_listings as
SELECT id, neighbourhood_cleansed,
    CAST(number_of_reviews AS INTEGER) AS number_of_reviews,
    CAST(review_scores_rating AS REAL) AS review_scores_rating,
    CAST(review_scores_accuracy AS REAL) AS review_scores_accuracy,
    CAST(review_scores_cleanliness AS REAL) AS review_scores_cleanliness,
    CAST(review_scores_checkin AS REAL) AS review_scores_checkin,
    CAST(review_scores_communication AS REAL) AS review_scores_communication,
    CAST(review_scores_location AS REAL) AS review_scores_location,
    CAST(review_scores_value AS REAL) AS review_scores_value
FROM listings
WHERE (review_scores_accuracy IS NOT NULL AND review_scores_accuracy <> '')
   AND (review_scores_cleanliness IS NOT NULL AND review_scores_cleanliness <> '')
   AND (review_scores_checkin IS NOT NULL AND review_scores_checkin <> '')
   AND (review_scores_communication IS NOT NULL AND review_scores_communication <> '')
   AND (review_scores_location IS NOT NULL AND review_scores_location <> '')
   AND (review_scores_value IS NOT NULL AND review_scores_value <> '')
   AND (review_scores_rating IS NOT NULL AND review_scores_rating <> '')
   AND CAST(number_of_reviews AS INTEGER) >= 10;
