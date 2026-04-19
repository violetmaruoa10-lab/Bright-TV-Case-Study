CREATE OR REPLACE VIEW BrightTV_Analysis AS
SELECT
    -- Unique subscriber identifier
    V.UserID0 AS UserID,

     -- Demographic information 
    TRIM(U.Gender) AS Gender,
    TRIM(U.Race) AS Race,
    CAST(U.Age AS INT) AS Age,
    TRIM(U.Province) AS Province,
    
    -- Channel watched during the session
    TRIM(V.Channel2) AS Channel,

    -- Original UTC timestamp
    CAST(V.RecordDate2 AS TIMESTAMP) AS RecordDate_UTC,

    -- South African date components
    DATE(FROM_UTC_TIMESTAMP(CAST(V.RecordDate2 AS TIMESTAMP), 'Africa/Johannesburg')) AS SA_Date,
    DATE_FORMAT(FROM_UTC_TIMESTAMP(CAST(V.RecordDate2 AS TIMESTAMP), 'Africa/Johannesburg'), 'MMMM') AS SA_Month_Name,
    DATE_FORMAT(FROM_UTC_TIMESTAMP(CAST(V.RecordDate2 AS TIMESTAMP), 'Africa/Johannesburg'), 'EEEE') AS SA_DayOfWeek_Name,
    HOUR(FROM_UTC_TIMESTAMP(CAST(V.RecordDate2 AS TIMESTAMP), 'Africa/Johannesburg')) AS SA_Hour,

    -- Time-of-day bucket for trend analysis
    CASE
        WHEN HOUR(FROM_UTC_TIMESTAMP(CAST(V.RecordDate2 AS TIMESTAMP), 'Africa/Johannesburg')) BETWEEN 0 AND 5 THEN 'Late Night'
        WHEN HOUR(FROM_UTC_TIMESTAMP(CAST(V.RecordDate2 AS TIMESTAMP), 'Africa/Johannesburg')) BETWEEN 6 AND 11 THEN 'Morning'
        WHEN HOUR(FROM_UTC_TIMESTAMP(CAST(V.RecordDate2 AS TIMESTAMP), 'Africa/Johannesburg')) BETWEEN 12 AND 17 THEN 'Afternoon'
        ELSE 'Evening'
    END AS Time_Bucket,

    -- Duration extracted from Excel-style timestamp
    HOUR(TRY_CAST(V.`Duration 2` AS TIMESTAMP)) AS Duration_Hours,
    MINUTE(TRY_CAST(V.`Duration 2` AS TIMESTAMP)) AS Duration_Minutes,
    SECOND(TRY_CAST(V.`Duration 2` AS TIMESTAMP)) AS Duration_Seconds,

    -- Total duration in minutes 
    ROUND(
        (
            HOUR(TRY_CAST(V.`Duration 2` AS TIMESTAMP)) * 3600 +
            MINUTE(TRY_CAST(V.`Duration 2` AS TIMESTAMP)) * 60 +
            SECOND(TRY_CAST(V.`Duration 2` AS TIMESTAMP))
        ) / 60.0,
        2
    ) AS Total_Duration_Minutes,

    1 AS Session_Count

FROM Viewership AS V
LEFT JOIN `User_Details` AS U
    ON V.UserID0 = U.UserID

-- Basic data quality filters
WHERE V.UserID0 IS NOT NULL
  AND V.RecordDate2 IS NOT NULL
  AND V.`Duration 2` IS NOT NULL
  AND TRIM(V.Channel2) <> '';






--Query to get the full new joined table
  SELECT *
FROM BrightTV_Analysis;

SELECT
    COUNT(*) AS Total_Sessions,
    COUNT(DISTINCT UserID) AS Unique_Users,
    ROUND(COUNT(*) * 1.0 / COUNT(DISTINCT UserID), 2) AS Avg_Sessions_Per_User
FROM BrightTV_Analysis;







--Consumption by Day of the Week
SELECT
    SA_DayOfWeek_Name,
    COUNT(*) AS Total_Sessions,
    SUM(Total_Duration_Minutes) AS Total_Minutes_Watched,
    ROUND(AVG(Total_Duration_Minutes), 2) AS Avg_Minutes_Per_Session
FROM BrightTV_Analysis
GROUP BY SA_DayOfWeek_Name
ORDER BY Total_Minutes_Watched DESC;






--Consumption by Hour of the Day
SELECT
    SA_Hour,
    COUNT(*) AS Total_Sessions,
    SUM(Total_Duration_Minutes) AS Total_Minutes_Watched
FROM BrightTV_Analysis
GROUP BY SA_Hour
ORDER BY SA_Hour;




--Most Popular Channels (by Sessions)
SELECT
    Channel,
    COUNT(*) AS Total_Sessions,
    SUM(Total_Duration_Minutes) AS Total_Minutes_Watched
FROM BrightTV_Analysis
GROUP BY Channel
ORDER BY Total_Sessions DESC;





--Channels with the Longest Viewing Time
SELECT
    Channel,
    ROUND(AVG(Total_Duration_Minutes), 2) AS Avg_Minutes_Per_Session,
    SUM(Total_Duration_Minutes) AS Total_Minutes_Watched
FROM BrightTV_Analysis
GROUP BY Channel
ORDER BY Avg_Minutes_Per_Session DESC;




--Demographic Insights
--Viewing by Gender

SELECT
    Gender,
    COUNT(*) AS Total_Sessions,
    SUM(Total_Duration_Minutes) AS Total_Minutes_Watched,
    ROUND(AVG(Total_Duration_Minutes), 2) AS Avg_Minutes_Per_Session
FROM BrightTV_Analysis
GROUP BY Gender
ORDER BY Total_Minutes_Watched DESC;






 

--Viewing by Province
SELECT
    Province,
    COUNT(*) AS Total_Sessions,
    SUM(Total_Duration_Minutes) AS Total_Minutes_Watched
FROM BrightTV_Analysis
GROUP BY Province
ORDER BY Total_Minutes_Watched DESC;



--Viewing by Age Group
SELECT
    CASE
        WHEN Age BETWEEN 13 AND 17 THEN '13-17'
        WHEN Age BETWEEN 18 AND 24 THEN '18-24'
        WHEN Age BETWEEN 25 AND 34 THEN '25-34'
        WHEN Age BETWEEN 35 AND 44 THEN '35-44'
        WHEN Age BETWEEN 45 AND 54 THEN '45-54'
        ELSE '55+'
    END AS Age_Group,
    COUNT(*) AS Total_Sessions,
    SUM(Total_Duration_Minutes) AS Total_Minutes_Watched
FROM BrightTV_Analysis
GROUP BY Age_Group
ORDER BY Total_Minutes_Watched DESC;






--Time Bucket Analysis
--Viewing by Time of Day
SELECT
    Time_Bucket,
    COUNT(*) AS Total_Sessions,
    SUM(Total_Duration_Minutes) AS Total_Minutes_Watched
FROM BrightTV_Analysis
GROUP BY Time_Bucket
ORDER BY Total_Minutes_Watched DESC;






--Best Content for Low-Consumption Days
SELECT
    SA_DayOfWeek_Name,
    Channel,
    COUNT(*) AS Total_Sessions,
    SUM(Total_Duration_Minutes) AS Total_Minutes_Watched
FROM BrightTV_Analysis
GROUP BY SA_DayOfWeek_Name, Channel
ORDER BY SA_DayOfWeek_Name, Total_Minutes_Watched DESC;







--Channel Preference by Gender
SELECT
    Gender,
    Channel,
    COUNT(*) AS Total_Sessions
FROM BrightTV_Analysis
GROUP BY Gender, Channel
ORDER BY Gender, Total_Sessions DESC;






--Checking age ranges
SELECT
    Age AS Age_Range
    
FROM BrightTV_Analysis
WHERE Age IS NOT NULL AND AGE BETWEEN 0 AND 18 ;