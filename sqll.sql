USE retail;
GO
SELECT name

FROM sys.tables;
-- ==========================================
-- Phase 1: Standard SQL Validation Queries
-- AI Customer Support Analytics Platform
-- Dataset: Customer Support on Twitter (TWCS)
-- ==========================================

-- 1. View Complete Dataset
SELECT *
FROM twcs;

-- 2. Count Total Records
SELECT COUNT(*) AS Total_Tweets
FROM twcs;

-- 3. Check Table Structure
EXEC sp_help 'twcs';

-- 4. Check NULL Values
SELECT *
FROM twcs
WHERE tweet_id IS NULL
   OR author_id IS NULL
   OR text IS NULL;

-- 5. Check Duplicate Tweet IDs
SELECT
    tweet_id,
    COUNT(*) AS Duplicate_Count
FROM twcs
GROUP BY tweet_id
HAVING COUNT(*) > 1;

-- 6. Check Unique Authors
SELECT DISTINCT author_id
FROM twcs
ORDER BY author_id;

-- 7. Customer vs Company Tweets
SELECT
    inbound,
    COUNT(*) AS Total_Tweets
FROM twcs
GROUP BY inbound;

-- 8. Total Unique Users
SELECT
    COUNT(DISTINCT author_id) AS Total_Users
FROM twcs;

-- 9. Date Range (Safe Conversion)
SELECT
    MIN(TRY_CONVERT(datetime, created_at)) AS First_Tweet,
    MAX(TRY_CONVERT(datetime, created_at)) AS Last_Tweet
FROM twcs;

-- 10. Tweets Per Day (Safe Conversion)
SELECT
    CAST(TRY_CONVERT(datetime, created_at) AS DATE) AS Tweet_Date,
    COUNT(*) AS Total_Tweets
FROM twcs
WHERE TRY_CONVERT(datetime, created_at) IS NOT NULL
GROUP BY CAST(TRY_CONVERT(datetime, created_at) AS DATE)
ORDER BY Tweet_Date;

-- 11. Average Tweet Length
SELECT
    AVG(LEN(text)) AS Average_Tweet_Length
FROM twcs;

-- 12. Longest Tweets
SELECT TOP 10
    tweet_id,
    LEN(text) AS Tweet_Length,
    text
FROM twcs
ORDER BY Tweet_Length DESC;

-- 13. Original Tweets vs Replies
SELECT
    CASE
        WHEN in_response_to_tweet_id IS NULL
            THEN 'Original Tweet'
        ELSE 'Reply'
    END AS Tweet_Type,
    COUNT(*) AS Total
FROM twcs
GROUP BY
CASE
    WHEN in_response_to_tweet_id IS NULL
        THEN 'Original Tweet'
    ELSE 'Reply'
END;

-- 14. Tweets Having Responses
SELECT
    COUNT(*) AS Tweets_With_Response
FROM twcs
WHERE response_tweet_id IS NOT NULL;

-- 15. Latest 20 Tweets (Safe Conversion)
SELECT TOP 20 *
FROM twcs
WHERE TRY_CONVERT(datetime, created_at) IS NOT NULL
ORDER BY TRY_CONVERT(datetime, created_at) DESC;

-- ==========================================
-- Phase 1 Completed Successfully
-- ==========================================

-- ==========================================
-- Phase 2: Business Analysis Queries
-- AI Customer Support Analytics Platform
-- Dataset: Customer Support on Twitter (TWCS)
-- ==========================================

-- 1. Total Tweets
SELECT COUNT(*) AS Total_Tweets
FROM twcs;

-- 2. Total Unique Users
SELECT COUNT(DISTINCT author_id) AS Total_Users
FROM twcs;

-- 3. Customer vs Company Tweets
SELECT
    inbound,
    COUNT(*) AS Total_Tweets
FROM twcs
GROUP BY inbound
ORDER BY Total_Tweets DESC;

-- 4. Top 10 Most Active Users
SELECT TOP 10
    author_id,
    COUNT(*) AS Total_Tweets
FROM twcs
GROUP BY author_id
ORDER BY Total_Tweets DESC;

-- 5. Top 10 Longest Tweets
SELECT TOP 10
    tweet_id,
    author_id,
    LEN(text) AS Tweet_Length
FROM twcs
ORDER BY Tweet_Length DESC;

-- 6. Average Tweet Length
SELECT
    AVG(LEN(text)) AS Average_Tweet_Length
FROM twcs;

-- 7. Original Tweets vs Replies
SELECT
    CASE
        WHEN in_response_to_tweet_id IS NULL
             THEN 'Original Tweet'
        ELSE 'Reply'
    END AS Tweet_Type,
    COUNT(*) AS Total
FROM twcs
GROUP BY
CASE
    WHEN in_response_to_tweet_id IS NULL
         THEN 'Original Tweet'
    ELSE 'Reply'
END;

-- 8. Tweets That Received Responses
SELECT
    COUNT(*) AS Tweets_With_Responses
FROM twcs
WHERE response_tweet_id IS NOT NULL;

-- 9. Response Rate
SELECT
    CAST(
        COUNT(response_tweet_id) * 100.0 / COUNT(*)
        AS DECIMAL(10,2)
    ) AS Response_Rate_Percentage
FROM twcs;

-- 10. Daily Tweet Volume
SELECT
    CAST(TRY_CONVERT(datetime, created_at) AS DATE) AS Tweet_Date,
    COUNT(*) AS Total_Tweets
FROM twcs
WHERE TRY_CONVERT(datetime, created_at) IS NOT NULL
GROUP BY CAST(TRY_CONVERT(datetime, created_at) AS DATE)
ORDER BY Tweet_Date;

-- 11. Monthly Tweet Volume
SELECT
    YEAR(TRY_CONVERT(datetime, created_at)) AS Tweet_Year,
    MONTH(TRY_CONVERT(datetime, created_at)) AS Tweet_Month,
    COUNT(*) AS Total_Tweets
FROM twcs
WHERE TRY_CONVERT(datetime, created_at) IS NOT NULL
GROUP BY
    YEAR(TRY_CONVERT(datetime, created_at)),
    MONTH(TRY_CONVERT(datetime, created_at))
ORDER BY Tweet_Year, Tweet_Month;

-- 12. Top 10 Days with Highest Tweets
SELECT TOP 10
    CAST(TRY_CONVERT(datetime, created_at) AS DATE) AS Tweet_Date,
    COUNT(*) AS Total_Tweets
FROM twcs
WHERE TRY_CONVERT(datetime, created_at) IS NOT NULL
GROUP BY CAST(TRY_CONVERT(datetime, created_at) AS DATE)
ORDER BY Total_Tweets DESC;

-- 13. Tweets by Hour of Day
SELECT
    DATEPART(HOUR, TRY_CONVERT(datetime, created_at)) AS Tweet_Hour,
    COUNT(*) AS Total_Tweets
FROM twcs
WHERE TRY_CONVERT(datetime, created_at) IS NOT NULL
GROUP BY DATEPART(HOUR, TRY_CONVERT(datetime, created_at))
ORDER BY Tweet_Hour;

-- 14. Average Tweet Length by User
SELECT TOP 10
    author_id,
    AVG(LEN(text)) AS Average_Tweet_Length
FROM twcs
GROUP BY author_id
ORDER BY Average_Tweet_Length DESC;

-- ==========================================
-- Final Dataset for Python / Power BI
-- AI Customer Support Analytics Platform
-- ==========================================

SELECT
    tweet_id,
    author_id,
    inbound,
    text,
    LEN(text) AS Tweet_Length,
    in_response_to_tweet_id,
    response_tweet_id,

    CASE
        WHEN in_response_to_tweet_id IS NULL
            THEN 'Original Tweet'
        ELSE 'Reply'
    END AS Tweet_Type,

    CASE
        WHEN response_tweet_id IS NULL
            THEN 'No'
        ELSE 'Yes'
    END AS Response_Received

FROM twcs;