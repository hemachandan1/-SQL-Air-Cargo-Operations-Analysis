create database airlineDB;
use airlinedb;
SELECT * FROM CUSTOMER;
SELECT * FROM PASSENGERS_ON_FLIGHTS;
SELECT * FROM ROUTES;
SELECT * FROM TICKET_DETAILS;

-- query 1 done ER Digram
-- query 2
create table route_details(
route_id int Primary key,
flight_num int check (flight_num>0),
origin_airport varchar(10),
Destination_airport varchar(10),
aircraft_id varchar(10),
distance_miles int check (distance_miles>0));

-- query3
SELECT C.FIRST_NAME, C.LAST_NAME, 
P.ROUTE_ID, P.TRAVEL_DATE, P.FLIGHT_NUM, 
R.ORIGIN_AIRPORT, R.DESTINATION_AIRPORT, R.AIRCRAFT_ID
FROM CUSTOMER AS C INNER JOIN  PASSENGERS_ON_FLIGHTS AS P
ON C.CUSTOMER_ID = P.CUSTOMER_ID
INNER JOIN ROUTES AS R 
ON P.ROUTE_ID = R.ROUTE_ID
WHERE P.ROUTE_ID BETWEEN 1 AND 25;

-- query 4
SELECT CLASS_ID, COUNT(CUSTOMER_ID) AS NO_OF_PASSENGERS, 
SUM(Price_per_ticket) AS TOTAL_REVENVE FROM ticket_details 
WHERE CLASS_ID='Bussiness'
GROUP BY CLASS_ID;

-- query 5
SELECT CONCAT(FIRST_NAME, ' ', LAST_NAME) AS FULL_NAME FROM CUSTOMER;

-- query 6
SELECT CONCAT(C.FIRST_NAME, ' ', C.LAST_NAME) AS FULL_NAME,
T.AIRCRAFT_ID, T.CLASS_ID 
FROM CUSTOMER AS C INNER JOIN ticket_details AS T
ON C.CUSTOMER_ID = T.CUSTOMER_ID;

-- query 7
SELECT C.FIRST_NAME, C.LAST_NAME,
T.AIRCRAFT_ID, T.CLASS_ID, T.BRAND
FROM CUSTOMER AS C INNER JOIN ticket_details AS T
ON C.CUSTOMER_ID = T.CUSTOMER_ID
WHERE T.BRAND='Emirates';

-- query 8
SELECT C.FIRST_NAME, C.LAST_NAME, 
P.CLASS_ID FROM CUSTOMER AS C INNER JOIN passengers_on_flights AS P
ON C.CUSTOMER_ID = P.CUSTOMER_ID
WHERE CLASS_ID = (SELECT CLASS_ID FROM passengers_on_flights GROUP BY CLASS_ID 
HAVING MAX(CLASS_ID)='Economy Plus'); -- used max function, but it dosent acts like max function it will give result 

-- query 9
SELECT IF(SUM(price_per_ticket) > 10000,
          'Crossed 10000', 'Not Crossed 10000') AS revenue_status
FROM ticket_details;
 
-- quey 10
CREATE USER 'chandan'@'localhost' IDENTIFIED BY '123456';
GRANT ALL PRIVILEGES ON airlines.* TO 'vennela'@'localhost';
FLUSH PRIVILEGES;

-- query 11
SELECT 
    class_id, 
    Price_per_ticket,
    MAX(Price_per_ticket) OVER (PARTITION BY class_id) AS max_price_per_class
FROM ticket_details;

-- Query 12
-- Create index for speed :
CREATE INDEX idx_route_id ON passengers_on_flights(route_id);

-- Query:
SELECT * 
FROM passengers_on_flights 
WHERE route_id = 4;

-- query 13
EXPLAIN
SELECT * FROM passengers_on_flights 
WHERE route_id = 4;

 -- query 14
 SELECT customer_id, aircraft_id, 
SUM(no_of_tickets * Price_per_ticket) AS total_price
FROM ticket_details
GROUP BY customer_id, aircraft_id WITH ROLLUP;

-- query 15
CREATE VIEW business_class_customers AS
SELECT customer_id, brand
FROM ticket_details
WHERE class_id = 'Bussiness'; 

-- query 16
DELIMITER //
CREATE PROCEDURE GetPassengersByRouteRange(IN start_route INT, IN end_route INT)
BEGIN
    DECLARE table_exists INT;
    
    SELECT COUNT(*) INTO table_exists
    FROM information_schema.tables 
    WHERE table_name = 'passengers_on_flights' AND table_schema = DATABASE();
    
    IF table_exists = 0 THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Table passengers_on_flights does not exist';
    ELSE
        SELECT * FROM passengers_on_flights
        WHERE route_id BETWEEN start_route AND end_route;
    END IF;
END //
DELIMITER ;


-- query 17
DELIMITER //
CREATE PROCEDURE GetLongDistanceRoutes()
BEGIN
    SELECT * FROM routes
    WHERE distance_miles > 2000;
END //
DELIMITER ;

-- query 18
DELIMITER //
CREATE PROCEDURE GroupDistanceTravel()
BEGIN
    SELECT flight_num,
        distance_miles,
        CASE 
            WHEN distance_miles >= 0 AND distance_miles <= 2000 THEN 'SDT'
            WHEN distance_miles > 2000 AND distance_miles <= 6500 THEN 'IDT'
            WHEN distance_miles > 6500 THEN 'LDT'
            ELSE 'Unknown'
        END AS distance_category
    FROM routes;
END //
DELIMITER ;

-- query 19

DELIMITER //

CREATE FUNCTION ComplimentaryServices(class VARCHAR(50))
RETURNS VARCHAR(3)
DETERMINISTIC
BEGIN
    RETURN IF(class IN ('Bussiness', 'Economy Plus'), 'Yes', 'No');
END //

CREATE PROCEDURE TicketComplimentaryInfo()
BEGIN
    SELECT 
        p_date, 
        customer_id, 
        class_id, 
        ComplimentaryServices(class_id) AS complimentary_services
    FROM ticket_details;
END //

DELIMITER ;

-- query 20
 DELIMITER //
CREATE PROCEDURE GetFirstScottCustomer()
BEGIN
    DECLARE done INT DEFAULT 0;
    DECLARE c_id INT;
    DECLARE f_name VARCHAR(50);
    DECLARE l_name VARCHAR(50);

    DECLARE cur CURSOR FOR
        SELECT customer_id, first_name, last_name 
        FROM customer
        WHERE last_name LIKE '%Scott'
        ORDER BY customer_id;

    DECLARE CONTINUE HANDLER FOR NOT FOUND SET done = 1;

    OPEN cur;

    FETCH cur INTO c_id, f_name, l_name;
    
    IF done = 0 THEN
        SELECT c_id AS customer_id, f_name AS first_name, l_name AS last_name;
    ELSE
        SELECT 'No customer found with last name ending Scott' AS Message;
    END IF;

    CLOSE cur;
END //
DELIMITER ;


