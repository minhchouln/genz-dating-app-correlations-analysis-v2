# Dating App Analytics 2.0 
# Original EDA and research questions retained, with precision and export fixes.
# Data is synthetic: findings are demonstrations, not evidence about real dating-app users.
# Run setup/import only when necessary. Execute analytical queries individually.
# Note: The positive outcome definition below follows the original analysis;
# verify the match_outcome categories against the distinct-values query.

create schema datingApp;
use datingApp;

CREATE TABLE `datingAppBehavior2025` (
  `gender` VARCHAR(32) NOT NULL,
  `sexual_orientation` VARCHAR(32) NOT NULL,
  `location_type` VARCHAR(32) NOT NULL,
  `income_bracket` VARCHAR(32) NOT NULL,
  `education_level` VARCHAR(32) NOT NULL,
  `interest_tags` VARCHAR(255) NOT NULL,
  `app_usage_time_min` SMALLINT UNSIGNED NOT NULL,
  `app_usage_time_label` VARCHAR(32) NOT NULL,
  `swipe_right_ratio` DECIMAL(4,2) NOT NULL,
  `swipe_right_label` VARCHAR(32) NOT NULL,
  `likes_received` SMALLINT UNSIGNED NOT NULL,
  `mutual_matches` SMALLINT UNSIGNED NOT NULL,
  `profile_pics_count` TINYINT UNSIGNED NOT NULL,
  `bio_length` SMALLINT UNSIGNED NOT NULL,
  `message_sent_count` SMALLINT UNSIGNED NOT NULL,
  `emoji_usage_rate` DECIMAL(4,2) NOT NULL,
  `last_active_hour` TINYINT UNSIGNED NOT NULL,
  `swipe_time_of_day` VARCHAR(32) NOT NULL,
  `match_outcome` VARCHAR(32) NOT NULL,
  `age` TINYINT UNSIGNED NOT NULL,
  `height_cm` SMALLINT UNSIGNED NOT NULL,
  `weight_kg` DECIMAL(5,1) NOT NULL,
  `zodiac_sign` VARCHAR(32) NOT NULL,
  `body_type` VARCHAR(32) NOT NULL,
  `relationship_intent` VARCHAR(32) NOT NULL
) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci;


LOAD DATA LOCAL INFILE '/Users/chou/Desktop/v2 project/dating_app_behavior.csv'
INTO TABLE `datingAppBehavior2025`
CHARACTER SET utf8mb4
FIELDS TERMINATED BY ',' OPTIONALLY ENCLOSED BY '"' ESCAPED BY '"'
LINES TERMINATED BY '\n'
IGNORE 1 LINES
(`gender`, `sexual_orientation`, `location_type`, `income_bracket`,
 `education_level`, `interest_tags`, `app_usage_time_min`,
 `app_usage_time_label`, `swipe_right_ratio`, `swipe_right_label`,
 `likes_received`, `mutual_matches`, `profile_pics_count`, `bio_length`,
 `message_sent_count`, `emoji_usage_rate`, `last_active_hour`,
 `swipe_time_of_day`, `match_outcome`, `age`, `height_cm`, `weight_kg`,
 `zodiac_sign`, `body_type`, `relationship_intent`);
 
select * from datingAppBehavior2025;

##Analysis 1: Overall dataset summary
#Question: What are the general characteristics and activity levels of users in this dataset?

SELECT
COUNT(*) AS total_users,
MIN(age) AS youngest_user,
MAX(age) AS oldest_user,
ROUND(AVG(age)) AS avg_age,
ROUND(AVG(app_usage_time_min)) AS avg_usage_minutes,
ROUND(AVG(swipe_right_ratio)) AS avg_swipe_right_ratio,
ROUND(AVG(likes_received)) AS avg_likes_received,
ROUND(AVG(mutual_matches)) AS avg_mutual_matches,
ROUND(AVG(message_sent_count)) AS avg_messages_sent
FROM datingAppBehavior2025;

##Analysis 2: Age distribution
#Question: How are dating app users distributed across age groups?

SELECT
    CASE
        WHEN age BETWEEN 18 AND 24 THEN '18-24'
        WHEN age BETWEEN 25 AND 34 THEN '25-34'
        WHEN age BETWEEN 35 AND 44 THEN '35-44'
        WHEN age BETWEEN 45 AND 54 THEN '45-54'
        ELSE '55+'
    END AS age_group,
    COUNT(*) AS total_users,
    ROUND(
        COUNT(*) * 100.0 /
        (SELECT COUNT(*) FROM datingAppBehavior2025),
        2
    ) AS percentage
FROM datingAppBehavior2025
GROUP BY age_group
ORDER BY MIN(age);

##Analysis 3: Gender and Sexual Orientation Distribution
#Question: How are dating app users distributed by gender and sexual orientation?

SELECT
    gender,
    sexual_orientation,
    COUNT(*) AS total_users,
    ROUND(
        COUNT(*) * 100.0 /
        SUM(COUNT(*)) OVER (PARTITION BY gender),
        2
    ) AS pct_within_gender
FROM datingAppBehavior2025
GROUP BY gender, sexual_orientation
ORDER BY gender, total_users DESC;


##Analysis 4: Location and Education Distribution
#Question: How does educational attainment vary across different location types?

SELECT
    location_type,
    education_level,
    COUNT(*) AS total_users,
    ROUND(
        COUNT(*) * 100.0 /
        SUM(COUNT(*)) OVER (PARTITION BY location_type),
        2
    ) AS pct_within_location
FROM datingAppBehavior2025
GROUP BY location_type, education_level
ORDER BY location_type, total_users DESC;


##Analysis 5: Relationship Intention Distribution
#Question: What types of relationships are dating app users looking for?

SELECT
    relationship_intent,
    COUNT(*) AS total_users,
    ROUND(
        COUNT(*) * 100.0 /
        (SELECT COUNT(*) FROM datingAppBehavior2025),
        2
    ) AS percentage
FROM datingAppBehavior2025
GROUP BY relationship_intent
ORDER BY total_users DESC;


##Analysis 6A: Body Type Distribution
#Question: How are dating app users distributed across different body types?

SELECT
    body_type,
    COUNT(*) AS total_users,
    ROUND(
        COUNT(*) * 100.0 /
        (SELECT COUNT(*) FROM datingAppBehavior2025),
        2
    ) AS percentage
FROM datingAppBehavior2025
GROUP BY body_type
ORDER BY total_users DESC;


##Analysis 6B: Zodiac Sign Distribution
#Question: How are dating app users distributed across the 12 zodiac signs?

SELECT
    zodiac_sign,
    COUNT(*) AS total_users,
    ROUND(
        COUNT(*) * 100.0 /
        (SELECT COUNT(*) FROM datingAppBehavior2025),
        2
    ) AS percentage
FROM datingAppBehavior2025
GROUP BY zodiac_sign
ORDER BY total_users DESC;


##Analysis 7: App Usage Patterns
#Question: How much time do users spend on the dating app across different activity categories?

SELECT
    app_usage_time_label,
    COUNT(*) AS total_users,
    MIN(app_usage_time_min) AS min_usage_min,
    MAX(app_usage_time_min) AS max_usage_min,
    ROUND(AVG(app_usage_time_min), 1) AS avg_usage_min,
    ROUND(
        COUNT(*) * 100.0 /
        (SELECT COUNT(*) FROM datingAppBehavior2025),
        2
    ) AS percentage
FROM datingAppBehavior2025
GROUP BY app_usage_time_label
ORDER BY avg_usage_min;


##Analysis 8: Swiping Behavior
#Question: How does right-swipe behavior differ across user activity categories?

SELECT
    swipe_right_label,
    COUNT(*) AS total_users,
    ROUND(AVG(swipe_right_ratio), 3) AS avg_right_swipe_ratio,
    ROUND(MIN(swipe_right_ratio), 3) AS min_right_swipe_ratio,
    ROUND(MAX(swipe_right_ratio), 3) AS max_right_swipe_ratio,
    ROUND(
        COUNT(*) * 100.0 /
        (SELECT COUNT(*) FROM datingAppBehavior2025),
        2
    ) AS percentage
FROM datingAppBehavior2025
GROUP BY swipe_right_label
ORDER BY avg_right_swipe_ratio DESC;


##Analysis 9: Likes, Matches, and Messaging Activity
#Question: What are the overall levels of likes received, mutual matches, and messages sent?

SELECT
COUNT(*) AS total_users,

SUM(likes_received) AS total_likes,
ROUND(AVG(likes_received), 2) AS avg_likes_per_user,

SUM(mutual_matches) AS total_matches,
ROUND(AVG(mutual_matches), 2) AS avg_matches_per_user,

SUM(message_sent_count) AS total_messages,
ROUND(AVG(message_sent_count), 2) AS avg_messages_per_user

FROM datingAppBehavior2025;


##Analysis 10: Match Outcome Distribution
#Question: What are the most common recorded match outcomes among dating app users?

SELECT
    match_outcome,
    COUNT(*) AS total_users,
    ROUND(
        COUNT(*) * 100.0 /
        (SELECT COUNT(*) FROM datingAppBehavior2025),
        2
    ) AS percentage
FROM datingAppBehavior2025
GROUP BY match_outcome
ORDER BY total_users DESC;



 
##RQ1: User Segmentation and Matching Success
#Question: Which demographic and relationship-intention segments have the highest engagement 
#and positive match outcomes?

SELECT
    CASE
        WHEN age BETWEEN 18 AND 24 THEN '18-24'
        WHEN age BETWEEN 25 AND 34 THEN '25-34'
        WHEN age BETWEEN 35 AND 44 THEN '35-44'
        WHEN age BETWEEN 45 AND 54 THEN '45-54'
        ELSE '55+'
    END AS age_group,
    gender,
    location_type,
    relationship_intent,
    COUNT(*) AS total_users,
    ROUND(AVG(app_usage_time_min), 1) AS avg_usage_min,
    ROUND(AVG(mutual_matches), 2) AS avg_matches,
    ROUND(
        100.0 * SUM(
            CASE
                WHEN match_outcome IN (
                    'Mutual Match',
                    'Instant Match',
                    'Date Happened',
                    'Relationship Formed'
                ) THEN 1
                ELSE 0
            END
        ) / COUNT(*),
        2
    ) AS positive_outcome_pct
FROM datingAppBehavior2025
GROUP BY
    age_group,
    gender,
    location_type,
    relationship_intent
HAVING COUNT(*) >= 20
ORDER BY positive_outcome_pct DESC, avg_matches DESC;
 
 

##RQ2A: Physical Characteristics and Dating Outcomes
#Question: How do gender, body type, and height relate to matching activity and positive dating outcomes?

SELECT
    gender,
    body_type,
    CASE
        WHEN height_cm < 160 THEN 'Below 160 cm'
        WHEN height_cm < 170 THEN '160-169 cm'
        WHEN height_cm < 180 THEN '170-179 cm'
        WHEN height_cm < 190 THEN '180-189 cm'
        ELSE '190+ cm'
    END AS height_group,
    COUNT(*) AS total_users,
    ROUND(AVG(likes_received), 2) AS avg_likes,
    ROUND(AVG(mutual_matches), 2) AS avg_matches,
    ROUND(
        100.0 * AVG(
            CASE
                WHEN match_outcome IN (
                    'Mutual Match',
                    'Instant Match',
                    'Date Happened',
                    'Relationship Formed'
                ) THEN 1
                ELSE 0
            END
        ),
        2
    ) AS positive_outcome_pct
FROM datingAppBehavior2025
GROUP BY gender, body_type, height_group
HAVING COUNT(*) >= 30
ORDER BY gender, positive_outcome_pct DESC;




##RQ2B: Lifestyle Interests and Dating Outcomes
#Question: Which self-reported interests are associated with higher average matches and positive dating outcomes?

WITH user_interests AS (
    SELECT
        TRIM(j.interest) AS interest,
        d.mutual_matches,
        d.match_outcome
    FROM datingAppBehavior2025 AS d
    CROSS JOIN JSON_TABLE(
        CONCAT(
            '["',
            REPLACE(
                REPLACE(d.interest_tags, '"', ''),
                ', ', '","'
            ),
            '"]'
        ),
        '$[*]' COLUMNS (
            interest VARCHAR(100) PATH '$'
        )
    ) AS j
    WHERE d.interest_tags IS NOT NULL
      AND TRIM(d.interest_tags) <> ''
)

SELECT
    interest,
    COUNT(*) AS total_users,
    ROUND(AVG(mutual_matches), 2) AS avg_matches,
    ROUND(
        100.0 * AVG(
            CASE
                WHEN match_outcome IN (
                    'Mutual Match',
                    'Instant Match',
                    'Date Happened',
                    'Relationship Formed'
                ) THEN 1
                ELSE 0
            END
        ),
        2
    ) AS positive_outcome_pct
FROM user_interests
GROUP BY interest
HAVING COUNT(*) >= 100
ORDER BY positive_outcome_pct DESC;



##RQ3: Zodiac Signs and Dating Behavior
#Question: Do users with different zodiac signs show differences in engagement, swiping behavior, 
#and dating outcomes?

WITH zodiac_stats AS (
    SELECT
        zodiac_sign,
        COUNT(*) AS total_users,
        ROUND(AVG(app_usage_time_min), 2) AS avg_usage_min,
        ROUND(AVG(swipe_right_ratio), 3) AS avg_swipe_ratio,
        ROUND(AVG(mutual_matches), 2) AS avg_matches,
        ROUND(
            100.0 * AVG(
                CASE
                    WHEN match_outcome IN (
                        'Mutual Match',
                        'Instant Match',
                        'Date Happened',
                        'Relationship Formed'
                    ) THEN 1
                    ELSE 0
                END
            ),
            2
        ) AS positive_outcome_pct
    FROM datingAppBehavior2025
    GROUP BY zodiac_sign
)

SELECT
    *,
    ROUND(
        positive_outcome_pct -
        (SELECT AVG(positive_outcome_pct) FROM zodiac_stats),
        2
    ) AS difference_from_avg_pp
FROM zodiac_stats
ORDER BY positive_outcome_pct DESC;



##RQ4: App Activity and Matching Efficiency
#Question: Do users with higher app usage and right-swipe ratios achieve more mutual matches per unit of app time?

WITH user_activity AS (
    SELECT
        CASE
            WHEN app_usage_time_min < 30 THEN '1. Below 30 min'
            WHEN app_usage_time_min < 60 THEN '2. 30-59 min'
            WHEN app_usage_time_min < 120 THEN '3. 60-119 min'
            WHEN app_usage_time_min < 240 THEN '4. 120-239 min'
            ELSE '5. 240+ min'
        END AS usage_group,

        CASE
            WHEN swipe_right_ratio < 0.25 THEN '1. Below 25%'
            WHEN swipe_right_ratio < 0.50 THEN '2. 25-49%'
            WHEN swipe_right_ratio < 0.75 THEN '3. 50-74%'
            ELSE '4. 75-100%'
        END AS swipe_group,

        app_usage_time_min,
        mutual_matches,
        swipe_right_ratio
    FROM datingAppBehavior2025
)

SELECT
    usage_group,
    swipe_group,
    COUNT(*) AS total_users,
    ROUND(AVG(app_usage_time_min), 1) AS avg_usage_min,
    ROUND(AVG(swipe_right_ratio), 3) AS avg_swipe_ratio,
    ROUND(AVG(mutual_matches), 2) AS avg_matches,
    ROUND(
        SUM(mutual_matches) * 100.0 /
        NULLIF(SUM(app_usage_time_min), 0),
        2
    ) AS matches_per_100_min
FROM user_activity
GROUP BY usage_group, swipe_group
HAVING COUNT(*) >= 30
ORDER BY usage_group, swipe_group;



##RQ5: Potential Premium-Feature Audience Segmentation
#Question: Which demographic and relationship-intention segments contain the highest proportions 
#of highly engaged users?

WITH usage_threshold AS (
    SELECT
        app_usage_time_min,
        CUME_DIST() OVER (ORDER BY app_usage_time_min) AS usage_percentile
    FROM datingAppBehavior2025
),

high_usage_cutoff AS (
    SELECT MIN(app_usage_time_min) AS cutoff_min
    FROM usage_threshold
    WHERE usage_percentile >= 0.75
),

user_segments AS (
    SELECT
        CASE
            WHEN age BETWEEN 18 AND 24 THEN '18-24'
            WHEN age BETWEEN 25 AND 34 THEN '25-34'
            WHEN age BETWEEN 35 AND 44 THEN '35-44'
            WHEN age BETWEEN 45 AND 54 THEN '45-54'
            ELSE '55+'
        END AS age_group,
        gender,
        relationship_intent,
        app_usage_time_min,
        mutual_matches
    FROM datingAppBehavior2025
)

SELECT
    age_group,
    gender,
    relationship_intent,
    COUNT(*) AS total_users,
    ROUND(AVG(app_usage_time_min), 1) AS avg_usage_min,
    ROUND(AVG(mutual_matches), 2) AS avg_matches,
    SUM(
        CASE
            WHEN app_usage_time_min >=
                (SELECT cutoff_min FROM high_usage_cutoff)
            THEN 1
            ELSE 0
        END
    ) AS high_engagement_users,
    ROUND(
        100.0 * AVG(
            CASE
                WHEN app_usage_time_min >=
                    (SELECT cutoff_min FROM high_usage_cutoff)
                THEN 1
                ELSE 0
            END
        ),
        2
    ) AS high_engagement_pct
FROM user_segments
GROUP BY age_group, gender, relationship_intent
HAVING COUNT(*) >= 50
ORDER BY high_engagement_pct DESC, avg_matches DESC;


##Tableau Export: User-Level Dataset
#Question: How can we export all original fields plus consistent groupings for interactive dashboards?

SELECT
    d.*,
    CASE
        WHEN age BETWEEN 18 AND 24 THEN '18-24'
        WHEN age BETWEEN 25 AND 34 THEN '25-34'
        WHEN age BETWEEN 35 AND 44 THEN '35-44'
        WHEN age BETWEEN 45 AND 54 THEN '45-54'
        ELSE '55+'
    END AS age_group,
    CASE
        WHEN height_cm < 160 THEN 'Below 160 cm'
        WHEN height_cm < 170 THEN '160-169 cm'
        WHEN height_cm < 180 THEN '170-179 cm'
        WHEN height_cm < 190 THEN '180-189 cm'
        ELSE '190+ cm'
    END AS height_group,
    CASE
        WHEN match_outcome IN (
            'Mutual Match', 'Instant Match', 'Date Happened', 'Relationship Formed'
        ) THEN 1
        ELSE 0
    END AS positive_outcome_flag
FROM datingAppBehavior2025 AS d;

##Tableau Export: Interest-Level Dataset (RQ2B)
#Question: How can comma-separated interests be split into rows for Tableau?

SELECT
    TRIM(j.interest) AS interest,
    COUNT(*) AS total_records,
    ROUND(AVG(d.mutual_matches), 2) AS avg_matches,
    ROUND(100.0 * AVG(CASE
        WHEN d.match_outcome IN (
            'Mutual Match', 'Instant Match', 'Date Happened', 'Relationship Formed'
        ) THEN 1 ELSE 0 END), 2) AS positive_outcome_pct
FROM datingAppBehavior2025 AS d
CROSS JOIN JSON_TABLE(
    CONCAT(
        '["',
        REPLACE(
            SUBSTRING(JSON_QUOTE(d.interest_tags), 2,
                      CHAR_LENGTH(JSON_QUOTE(d.interest_tags)) - 2),
            ',', '","'
        ),
        '"]'
    ),
    '$[*]' COLUMNS (interest VARCHAR(100) PATH '$')
) AS j
WHERE TRIM(j.interest) <> ''
GROUP BY TRIM(j.interest)
HAVING COUNT(*) >= 100
ORDER BY positive_outcome_pct DESC;

