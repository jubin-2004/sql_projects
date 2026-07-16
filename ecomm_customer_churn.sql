 -- WAREHOUSETOHOME MEAN IMPUTATION
 SET SQL_SAFE_UPDATES = 0;
UPDATE customer_churn
SET WarehouseToHome = (
    SELECT avg_value FROM (
        SELECT ROUND(AVG(WarehouseToHome)) AS avg_value FROM customer_churn
    ) AS temp
)
WHERE WarehouseToHome IS NULL;


-- HOURSPENDONAPP MEAN IMPUTATION
SET SQL_SAFE_UPDATES = 0;
UPDATE customer_churn
SET HourSpendOnApp = (
    SELECT avg_value FROM (
        SELECT ROUND(AVG(HourSpendOnApp)) AS avg_value FROM customer_churn
    ) AS temp
)
WHERE HourSpendOnApp IS NULL;


-- ORDERAMOUNTHIKEFROMLASTYEAR MEAN IMPUTATION --
SET SQL_SAFE_UPDATES = 0;
UPDATE customer_churn
SET OrderAmountHikeFromlastYear = (
    SELECT avg_value FROM (
        SELECT ROUND(AVG(OrderAmountHikeFromlastYear)) AS avg_value FROM customer_churn
    ) AS temp
)
WHERE OrderAmountHikeFromlastYear IS NULL;


-- AYSINCELASTORDER MEAN IMPUTATION --
SET SQL_SAFE_UPDATES = 0;
UPDATE customer_churn
SET DaySinceLastOrder = (
    SELECT avg_value FROM (
        SELECT ROUND(AVG(DaySinceLastOrder)) AS avg_value FROM customer_churn
    ) AS temp
)
WHERE DaySinceLastOrder IS NULL;
SET SQL_SAFE_UPDATES = 1;

select * from customer_churn;

-- TENURE MODE IMPUTATION
SET SQL_SAFE_UPDATES = 0;
UPDATE customer_churn
SET Tenure = (
    SELECT tenure_mode FROM (
        SELECT Tenure AS tenure_mode, COUNT(Tenure) AS cnt FROM customer_churn WHERE Tenure IS NOT NULL GROUP BY Tenure ORDER BY cnt DESC LIMIT 1
    ) AS temp
)
WHERE Tenure IS NULL;

-- COUPONUSED MODE IMPUTATION 
SET SQL_SAFE_UPDATES = 0;
UPDATE customer_churn
SET Tenure = (
    SELECT tenure_mode FROM (
        SELECT Tenure AS tenure_mode, COUNT(Tenure) AS cnt FROM customer_churn WHERE Tenure IS NOT NULL GROUP BY Tenure ORDER BY cnt DESC LIMIT 1
    ) AS temp
)
WHERE Tenure IS NULL;


-- ORDERCOUNT MODE IMPUTATION
SET SQL_SAFE_UPDATES = 0;

UPDATE customer_churn
SET OrderCount = (
    SELECT order_mode FROM (
        SELECT OrderCount AS order_mode, COUNT(OrderCount) AS cnt FROM customer_churn WHERE OrderCount IS NOT NULL GROUP BY OrderCount ORDER BY cnt DESC LIMIT 1
    ) AS temp
)
WHERE OrderCount IS NULL;

SET SQL_SAFE_UPDATES = 1;
select * FROM customer_churn;

-- REMOVE OUTLIERS FROM WAREHOUSETOHOME
SET SQL_SAFE_UPDATES = 0;
DELETE FROM customer_churn
WHERE WarehouseToHome > 100;
SELECT * FROM customer_churn;


-- FIX INCONSISTANT VALUES
SET SQL_SAFE_UPDATES = 0;
UPDATE customer_churn
SET PreferredLoginDevice='Mobile Phone'
WHERE PreferredLoginDevice='Phone';

UPDATE customer_churn
SET PreferedOrderCat='Mobile Phone'
WHERE PreferedOrderCat='Mobile';

UPDATE customer_churn
SET PreferredPaymentMode='Cash on Delivery'
WHERE PreferredPaymentMode='COD';

UPDATE customer_churn
SET PreferredPaymentMode='Credit Card'
WHERE PreferredPaymentMode='CC';
select * FROM customer_churn;

-- RENAME COLUMNS
SET SQL_SAFE_UPDATES = 0;
ALTER TABLE customer_churn
RENAME COLUMN PreferedOrderCat TO PreferredOrderCat;

ALTER TABLE customer_churn
RENAME COLUMN HourSpendOnApp TO HoursSpentOnApp;


-- CREATE NEW COLUMN 
SET SQL_SAFE_UPDATES = 0;
ALTER TABLE customer_churn
ADD ComplaintReceived VARCHAR(5);

UPDATE customer_churn
SET ComplaintReceived =
CASE
WHEN Complain = 1 THEN 'Yes'
ELSE 'No'
END;

ALTER TABLE customer_churn
ADD ChurnStatus VARCHAR(10);

UPDATE customer_churn
SET ChurnStatus =
CASE
WHEN Churn = 1 THEN 'Churned'
ELSE 'Active'
END;

-- DROP COLUMNS
SET SQL_SAFE_UPDATES = 0;
ALTER TABLE customer_churn
DROP COLUMN Churn;

ALTER TABLE customer_churn
DROP COLUMN Complain;
select * from customer_churn;

-- DATA EXPLORATION AND ANALYSIS
SET SQL_SAFE_UPDATES = 0;
SELECT ChurnStatus, COUNT(*)
FROM customer_churn
GROUP BY ChurnStatus;
SELECT AVG(Tenure), SUM(CashbackAmount)
FROM customer_churn
WHERE ChurnStatus='Churned';

SELECT
(COUNT(*)*100.0/
(SELECT COUNT(*)
FROM customer_churn
WHERE ChurnStatus='Churned')) AS ComplaintPercentage
FROM customer_churn
WHERE ChurnStatus='Churned'
AND ComplaintReceived='Yes';

SELECT CityTier,COUNT(*) AS Total
FROM customer_churn
WHERE ChurnStatus='Churned'
AND PreferredOrderCat='Laptop & Accessory'
GROUP BY CityTier
ORDER BY Total DESC
LIMIT 1;

SELECT PreferredPaymentMode,COUNT(*) AS Total
FROM customer_churn
WHERE ChurnStatus='Active'
GROUP BY PreferredPaymentMode
ORDER BY Total DESC
LIMIT 1;

SELECT SUM(OrderAmountHikeFromlastYear)
FROM customer_churn
WHERE MaritalStatus='Single'
AND PreferredLoginDevice='Mobile Phone';


SELECT AVG(NumberOfDeviceRegistered)
FROM customer_churn
WHERE PreferredPaymentMode='UPI';

SELECT CityTier,COUNT(*) AS TotalCustomers
FROM customer_churn
GROUP BY CityTier
ORDER BY TotalCustomers DESC
LIMIT 1;

SELECT Gender,SUM(CouponUsed) AS TotalCoupons
FROM customer_churn
GROUP BY Gender
ORDER BY TotalCoupons DESC
LIMIT 1;

SELECT
PreferredOrderCat,
COUNT(*) AS TotalCustomers,
MAX(HoursSpentOnApp) AS MaxHours
FROM customer_churn
GROUP BY PreferredOrderCat;

SELECT SUM(OrderCount)
FROM customer_churn
WHERE PreferredPaymentMode='Credit Card'
AND SatisfactionScore=
(
SELECT MAX(SatisfactionScore)
FROM customer_churn
);

SELECT AVG(SatisfactionScore)
FROM customer_churn
WHERE ComplaintReceived='Yes';

SELECT DISTINCT PreferredOrderCat
FROM customer_churn
WHERE CouponUsed>5;

SELECT
PreferredOrderCat,
AVG(CashbackAmount) AS AvgCashback
FROM customer_churn
GROUP BY PreferredOrderCat
ORDER BY AvgCashback DESC
LIMIT 3;

SELECT PreferredPaymentMode
FROM customer_churn
GROUP BY PreferredPaymentMode
HAVING AVG(Tenure)=10
AND SUM(OrderCount)>500;

SELECT
CASE
WHEN WarehouseToHome<=5 THEN 'Very Close Distance'
WHEN WarehouseToHome<=10 THEN 'Close Distance'
WHEN WarehouseToHome<=15 THEN 'Moderate Distance'
ELSE 'Far Distance'
END AS DistanceCategory,
ChurnStatus,
COUNT(*) AS TotalCustomers
FROM customer_churn
GROUP BY DistanceCategory,ChurnStatus
ORDER BY DistanceCategory;

SELECT *
FROM customer_churn
WHERE MaritalStatus='Married'
AND CityTier=1
AND OrderCount>
(
SELECT AVG(OrderCount)
FROM customer_churn
);

CREATE TABLE customer_returns(
ReturnID INT PRIMARY KEY,
CustomerID INT,
ReturnDate DATE,
RefundAmount INT
);
INSERT INTO customer_returns VALUES
(1001,50022,'2023-01-01',2130),
(1002,50316,'2023-01-23',2000),
(1003,51099,'2023-02-14',2290),
(1004,52321,'2023-03-08',2510),
(1005,52928,'2023-03-20',3000),
(1006,53749,'2023-04-17',1740),
(1007,54206,'2023-04-21',3250),
(1008,54838,'2023-04-30',1990);
select * from customer_returns;

SELECT
r.*,
c.CustomerID,
c.ChurnStatus,
c.ComplaintReceived
FROM customer_returns r
JOIN customer_churn c
ON r.CustomerID=c.CustomerID
WHERE c.ChurnStatus='Churned'
AND c.ComplaintReceived='Yes';





  
