/*
----------------------------------------------------------
CUSTOMER SEGMENTATION - MARKETING CAMPAIGN DATA SQL ANALYSIS

Cleaned, Corrected & Porfolio-Ready 
Author: Moses Kayode (Data Analyst)
email: iamtherealmoses423416@gmail.

-----------------------------------------------------------
*/

USE marketingdata;

SELECT * FROM marketingdata.`marketingdata`;

/*Find customer segmentation by Age Group
*/
SELECT
AgeGroup,
Customer_id,
Income,
TotalSpend
FROM marketingdata;

/* Find customer segmentation by marital status 
*/
SELECT
MaritalStatus,
COUNT(*) AS Total_Customers,
ROUND(AVG(Income),2) AS Avg_Income,
ROUND(AVG(TotalSpend), 2) AS Avg_Spending
FROM marketingdata
GROUP BY MaritalStatus
ORDER BY Avg_Spending DESC;

/*Find customer segmentation by education level
*/

SELECT
EducationLevel, 
COUNT(*) AS Total_Customers, 
ROUND(AVG(Income), 2) AS Avg_Income,
ROUND(AVG(TotalSpend), 2) AS Avg_Spending
FROM marketingdata
GROUP BY EducationLevel
ORDER BY Avg_Income DESC;


/*Find the effect on household size on spending
*/

SELECT
Customer_id,
	CASE
		WHEN KidHome = 0 AND TeenHome = 0 THEN 'No Children'
        WHEN KidHome >= 1 AND TeenHome = 0 THEN 'Kids Only'
        WHEN KidHome = 0 AND TeenHome >= 1 THEN 'Teens Only'
        WHEN KidHome >= 1 AND TeenHome >= 1 THEN 'Mixed Household'
        END AS HouseholdType,
    TotalSpend,
    Income
    FROM marketingdata;


/*Identify which purchase channels dominate and which customers are valuable
*/

SELECT
CASE
WHEN NumStorePurchases >= NumWebPurchases AND NumStorePurchases >= NumCatalogPurchases THEN 'Store Shopper'
WHEN NumWebPurchases >= NumStorePurchases AND NumWebPurchases >= NumCatalogPurchases THEN 'Web Shopper'
ELSE 'Catalog Shopper'
END AS Preferred_Channel, 
COUNT(*) AS Total_Customers,
ROUND(AVG(Income), 2) AS Avg_Income, 
ROUND(AVG(NumDealsPurchases), 2) AS AvgDiscount_Usage, 
ROUND(AVG(TotalSpend), 2) AS Avg_Spending
FROM marketingdata
GROUP BY Preferred_Channel
ORDER BY Avg_Spending;


/*Group customers on how recent and how frequent they purchase
*/

SELECT 
CASE
WHEN Recency <= 30 THEN 'Very Recent'
WHEN Recency BETWEEN 31 AND 90 THEN 'Recent'
ELSE 'Inactive'
END AS Recency_Group,
ROUND(AVG(NumWebPurchases+NumStorePurchases+NumCatalogPurchases), 2) AS Avg_Frequency,
ROUND(AVG(TotalSpend), 2) AS Avg_Spending,
COUNT(*) AS Total_Customers
FROM marketingdata
GROUP BY Recency_Group
ORDER BY Avg_Spending DESC;


/*Find what kinds of customers respond to campaigns
*/

SELECT
Response, 
ROUND(AVG(Income),2) AS AvgIncome,
ROUND(AVG(TotalSpend),2) AS AvgSpending, 
COUNT(*) AS TotalCustomers
FROM marketingdata
GROUP BY Response
ORDER BY AvgSpending;


/*Identify top spender customers
*/

WITH SpendingRank AS (
SELECT
Customer_id, TotalSpend, 
NTILE(10) OVER (ORDER BY TotalSpend DESC) AS SpendingDecile
FROM marketingdata
)
SELECT
Customer_id, 
CASE
WHEN SpendingDecile <= 1 THEN 'VIP'
WHEN SpendingDecile BETWEEN 2 AND 7 THEN 'Regular'
ELSE 'Low Spender'
END AS CustomerTier,
TotalSpend
FROM SpendingRank;

/*Creating Customer Profile as View
*/

CREATE VIEW customerSegments AS 
SELECT
Customer_id,
MaritalStatus, 
EducationLevel,
Income,
(Kidhome+Teenhome) AS ParentCustomer, 
Recency, 
(NumWebPurchases+NumStorePurchases+NumCatalogPurchases) AS TotalPurchases, 
TotalSpend,
Response
FROM marketingdata;


/*Converting the analysis made into tables
*/

/*No.1: Creating Demographic analysis as marital_segmentation
*/

CREATE TABLE marital_segmentation 
AS 
SELECT
Customer_id,
MaritalStatus,
Income,
TotalSpend
FROM marketingdata;

SELECT * FROM marital_segmentation;


/*No.2: Creating Demographic analysis as education_segmentation
*/

CREATE TABLE education_segmentation
AS
SELECT
Customer_id, 
EducationLevel, 
Income,
TotalSpend
FROM marketingdata;

SELECT * FROM education_segmentation;


/*No.3: Creating household analysis as household_segmentation
*/

CREATE TABLE household_segmentation
AS
SELECT
Customer_id,
	CASE
		WHEN KidHome = 0 AND TeenHome = 0 THEN 'No Children'
        WHEN KidHome >= 1 AND TeenHome = 0 THEN 'Kids Only'
        WHEN KidHome = 0 AND TeenHome >= 1 THEN 'Teens Only'
        WHEN KidHome >= 1 AND TeenHome >= 1 THEN 'Mixed Household'
        END AS HouseholdType,
    TotalSpend,
    Income
    FROM marketingdata;

SELECT * FROM household_segmentation;


/*No.4: Creating Customers shopping analysis as behavioral_segmentation
*/

CREATE TABLE behavioral_segmentation
AS
SELECT
Customer_id,
CASE
WHEN NumStorePurchases >= NumWebPurchases AND NumStorePurchases >= NumCatalogPurchases THEN 'Store Shopper'
WHEN NumWebPurchases >= NumStorePurchases AND NumWebPurchases >= NumCatalogPurchases THEN 'Web Shopper'
ELSE 'Catalog Shopper'
END AS Preferred_Channel, 
Income, 
NumDealsPurchases, 
TotalSpend
FROM marketingdata;

SELECT * FROM behavioral_segmentation;


/*No.5: Creating Recency, Frequency, and Monetary (RFM) analysis as RFM_segmentation
*/

CREATE TABLE RFM_segmentation
AS
SELECT 
Customer_id,
Recency,
(NumWebPurchases+NumStorePurchases+NumCatalogPurchases) AS Frequency,
TotalSpend,
CASE
WHEN Recency <= 30 THEN 'Very Recent'
WHEN Recency BETWEEN 31 AND 90 THEN 'Recent'
ELSE 'Inactive'
END AS Recency_Group,
CASE
WHEN (NumWebPurchases+NumStorePurchases+NumCatalogPurchases) >= 10 THEN 'High Frequency'
WHEN (NumWebPurchases+NumStorePurchases+NumCatalogPurchases) BETWEEN 4 AND 9 THEN 'Medium Frequency'
ELSE 'Medium Frequency'
END AS Frequency_Group,
CASE 
WHEN TotalSpend >= 1500 THEN 'High Value'
WHEN TotalSpend BETWEEN 500 AND 1499 THEN 'Medium Value'
ELSE 'Low Value'
END AS Monetary_Group
FROM marketingdata;

SELECT * FROM RFM_segmentation;


/*No.6: Campaign response analysis as campaign_response_segmentation
*/

CREATE TABLE campaign_response_segmentation
AS 
SELECT
Customer_id,
Response,  
Income, 
TotalSpend, 
Recency
FROM marketingdata;

SELECT * FROM campaign_response_segmentation;


/*No.7: High Value Customer analysis as customer_tier_segmentation
*/

CREATE TABLE customer_tier_segmentation
AS
WITH SpendingRank AS (
SELECT
Customer_id, TotalSpend, 
NTILE(10) OVER (ORDER BY TotalSpend DESC) AS SpendingDecile
FROM marketingdata
)
SELECT
Customer_id, 
CASE
WHEN SpendingDecile <= 1 THEN 'VIP'
WHEN SpendingDecile BETWEEN 2 AND 7 THEN 'Regular'
ELSE 'Low Spender'
END AS CustomerTier,
TotalSpend
FROM SpendingRank;


SELECT * FROM customer_tier_segmentation;


/*No.8: Creating Demographic analysis as AgeGroup_segmentation
*/

CREATE TABLE AgeGroup_segmentation
AS 
SELECT
AgeGroup,
Customer_id,
Income,
TotalSpend
FROM marketingdata;

SELECT * FROM AgeGroup_segmentation;