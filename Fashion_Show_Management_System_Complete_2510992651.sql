-- =====================================================================
-- CHITKARA UNIVERSITY - BTECH CSE (AI/ML)
-- DATABASE MANAGEMENT SYSTEMS (DBMS) COMPLETE SQL SCRIPT
-- Project: Fashion Show & Designer Collection Management System
-- Student: Yuvakshi Singh | Roll No.: 2510992651 | Section: G14
-- Target DBMS: MySQL 8.0 (18 BCNF-Normalized Tables)
-- =====================================================================

CREATE DATABASE IF NOT EXISTS fashion_show_db;
USE fashion_show_db;

-- =====================================================================
-- PHASE 3: DDL - 18 BCNF-NORMALIZED TABLES (STRICT TOPOLOGICAL ORDER)
-- =====================================================================

-- Table 1: Fashion_Brand
CREATE TABLE IF NOT EXISTS Fashion_Brand (
    Brand_ID INT PRIMARY KEY AUTO_INCREMENT,
    Brand_Name VARCHAR(100) NOT NULL UNIQUE,
    Founded_Year SMALLINT CHECK (Founded_Year IS NULL OR (Founded_Year >= 1800 AND Founded_Year <= 2026)),
    Country VARCHAR(60),
    Contact_Email VARCHAR(120),
    Website VARCHAR(255)
);

-- Table 2: Designer
CREATE TABLE IF NOT EXISTS Designer (
    Designer_ID INT PRIMARY KEY AUTO_INCREMENT,
    First_Name VARCHAR(60) NOT NULL,
    Last_Name VARCHAR(60) NOT NULL,
    Contact_Number VARCHAR(20),
    Email_ID VARCHAR(120) NOT NULL UNIQUE,
    Experience_Years SMALLINT NOT NULL DEFAULT 0 CHECK (Experience_Years >= 0),
    Brand_ID INT NOT NULL,
    CONSTRAINT fk_designer_brand FOREIGN KEY (Brand_ID)
        REFERENCES Fashion_Brand (Brand_ID)
        ON UPDATE CASCADE ON DELETE RESTRICT
);

-- Table 3: Designer_Specialization (1NF Multivalued Attribute Table)
CREATE TABLE IF NOT EXISTS Designer_Specialization (
    Designer_ID INT NOT NULL,
    Specialization VARCHAR(80) NOT NULL,
    PRIMARY KEY (Designer_ID, Specialization),
    CONSTRAINT fk_designer_spec_designer FOREIGN KEY (Designer_ID)
        REFERENCES Designer (Designer_ID)
        ON UPDATE CASCADE ON DELETE CASCADE
);

-- Table 4: Collection
CREATE TABLE IF NOT EXISTS Collection (
    Collection_ID INT PRIMARY KEY AUTO_INCREMENT,
    Collection_Name VARCHAR(120) NOT NULL,
    Season VARCHAR(30),
    Year SMALLINT,
    Theme VARCHAR(100),
    Description TEXT,
    Launch_Date DATE,
    Status VARCHAR(20) NOT NULL DEFAULT 'Draft'
        CHECK (Status IN ('Draft', 'Ready', 'Presented', 'Archived')),
    Designer_ID INT NOT NULL,
    CONSTRAINT fk_collection_designer FOREIGN KEY (Designer_ID)
        REFERENCES Designer (Designer_ID)
        ON UPDATE CASCADE ON DELETE RESTRICT
);

-- Table 5: Fabric
CREATE TABLE IF NOT EXISTS Fabric (
    Fabric_ID INT PRIMARY KEY AUTO_INCREMENT,
    Fabric_Name VARCHAR(100) NOT NULL,
    Material_Type VARCHAR(60),
    Texture VARCHAR(60),
    Color VARCHAR(40),
    Supplier_Name VARCHAR(120),
    Cost_Per_Meter DECIMAL(10,2) NOT NULL CHECK (Cost_Per_Meter > 0)
);

-- Table 6: Garment
CREATE TABLE IF NOT EXISTS Garment (
    Garment_ID INT PRIMARY KEY AUTO_INCREMENT,
    Garment_Code VARCHAR(30) NOT NULL UNIQUE,
    Garment_Name VARCHAR(120) NOT NULL,
    Garment_Type VARCHAR(60),
    Size VARCHAR(20),
    Color VARCHAR(40),
    Estimated_Value DECIMAL(10,2) CHECK (Estimated_Value IS NULL OR Estimated_Value >= 0),
    Status VARCHAR(20) NOT NULL DEFAULT 'Sample'
        CHECK (Status IN ('Sample', 'Ready', 'Alteration', 'Retired')),
    Collection_ID INT NOT NULL,
    Fabric_ID INT NOT NULL,
    CONSTRAINT fk_garment_collection FOREIGN KEY (Collection_ID)
        REFERENCES Collection (Collection_ID)
        ON UPDATE CASCADE ON DELETE RESTRICT,
    CONSTRAINT fk_garment_fabric FOREIGN KEY (Fabric_ID)
        REFERENCES Fabric (Fabric_ID)
        ON UPDATE CASCADE ON DELETE RESTRICT
);

-- Table 7: Venue
CREATE TABLE IF NOT EXISTS Venue (
    Venue_ID INT PRIMARY KEY AUTO_INCREMENT,
    Venue_Name VARCHAR(120) NOT NULL,
    Street VARCHAR(120),
    City VARCHAR(60),
    State VARCHAR(60),
    Pincode VARCHAR(12),
    Capacity INT NOT NULL CHECK (Capacity > 0),
    Contact_Number VARCHAR(20)
);

-- Table 8: Venue_Facility (1NF Multivalued Attribute Table)
CREATE TABLE IF NOT EXISTS Venue_Facility (
    Venue_ID INT NOT NULL,
    Facility VARCHAR(80) NOT NULL,
    PRIMARY KEY (Venue_ID, Facility),
    CONSTRAINT fk_venue_facility_venue FOREIGN KEY (Venue_ID)
        REFERENCES Venue (Venue_ID)
        ON UPDATE CASCADE ON DELETE CASCADE
);

-- Table 9: Fashion_Show
CREATE TABLE IF NOT EXISTS Fashion_Show (
    Show_ID INT PRIMARY KEY AUTO_INCREMENT,
    Show_Name VARCHAR(120) NOT NULL,
    Show_Date DATE NOT NULL,
    Start_Time TIME NOT NULL,
    End_Time TIME NOT NULL,
    Show_Type VARCHAR(50),
    Status VARCHAR(20) NOT NULL DEFAULT 'Planned'
        CHECK (Status IN ('Planned', 'Confirmed', 'Completed', 'Cancelled')),
    Expected_Audience INT CHECK (Expected_Audience IS NULL OR Expected_Audience >= 0),
    Venue_ID INT NOT NULL,
    CONSTRAINT chk_show_times CHECK (Start_Time < End_Time),
    CONSTRAINT fk_show_venue FOREIGN KEY (Venue_ID)
        REFERENCES Venue (Venue_ID)
        ON UPDATE CASCADE ON DELETE RESTRICT
);

-- Table 10: Show_Segment (Weak Entity Dependent on Fashion_Show)
CREATE TABLE IF NOT EXISTS Show_Segment (
    Show_ID INT NOT NULL,
    Segment_Number INT NOT NULL,
    Segment_Name VARCHAR(100) NOT NULL,
    Theme VARCHAR(100),
    Start_Time TIME NOT NULL,
    End_Time TIME NOT NULL,
    Sequence_Order INT NOT NULL,
    PRIMARY KEY (Show_ID, Segment_Number),
    UNIQUE (Show_ID, Sequence_Order),
    CONSTRAINT chk_segment_times CHECK (Start_Time < End_Time),
    CONSTRAINT fk_segment_show FOREIGN KEY (Show_ID)
        REFERENCES Fashion_Show (Show_ID)
        ON UPDATE CASCADE ON DELETE CASCADE
);

-- Table 11: Model
CREATE TABLE IF NOT EXISTS Model (
    Model_ID INT PRIMARY KEY AUTO_INCREMENT,
    First_Name VARCHAR(60) NOT NULL,
    Last_Name VARCHAR(60) NOT NULL,
    Contact_Number VARCHAR(20),
    Email_ID VARCHAR(120) UNIQUE,
    Height DECIMAL(5,2) CHECK (Height IS NULL OR Height > 0),
    Bust DECIMAL(5,2) CHECK (Bust IS NULL OR Bust > 0),
    Waist DECIMAL(5,2) CHECK (Waist IS NULL OR Waist > 0),
    Hip DECIMAL(5,2) CHECK (Hip IS NULL OR Hip > 0),
    Availability_Status VARCHAR(20)
);

-- Table 12: Model_Specialization (1NF Multivalued Attribute Table)
CREATE TABLE IF NOT EXISTS Model_Specialization (
    Model_ID INT NOT NULL,
    Specialization VARCHAR(80) NOT NULL,
    PRIMARY KEY (Model_ID, Specialization),
    CONSTRAINT fk_model_spec_model FOREIGN KEY (Model_ID)
        REFERENCES Model (Model_ID)
        ON UPDATE CASCADE ON DELETE CASCADE
);

-- Table 13: Model_Assignment (Associative Entity: Model M:N Show_Segment)
CREATE TABLE IF NOT EXISTS Model_Assignment (
    Assignment_ID INT PRIMARY KEY AUTO_INCREMENT,
    Model_ID INT NOT NULL,
    Show_ID INT NOT NULL,
    Segment_Number INT NOT NULL,
    Appearance_Order INT NOT NULL,
    Assigned_Garment_ID INT,
    Walk_Status VARCHAR(20) NOT NULL DEFAULT 'Scheduled'
        CHECK (Walk_Status IN ('Scheduled', 'Confirmed', 'Completed', 'Withdrawn')),
    Notes TEXT,
    UNIQUE (Show_ID, Segment_Number, Appearance_Order),
    CONSTRAINT fk_ma_model FOREIGN KEY (Model_ID)
        REFERENCES Model (Model_ID)
        ON UPDATE CASCADE ON DELETE RESTRICT,
    CONSTRAINT fk_ma_segment FOREIGN KEY (Show_ID, Segment_Number)
        REFERENCES Show_Segment (Show_ID, Segment_Number)
        ON UPDATE CASCADE ON DELETE CASCADE,
    CONSTRAINT fk_ma_garment FOREIGN KEY (Assigned_Garment_ID)
        REFERENCES Garment (Garment_ID)
        ON UPDATE CASCADE ON DELETE SET NULL
);

-- Table 14: Stylist
CREATE TABLE IF NOT EXISTS Stylist (
    Stylist_ID INT PRIMARY KEY AUTO_INCREMENT,
    Name VARCHAR(120) NOT NULL,
    Contact_Number VARCHAR(20),
    Specialization VARCHAR(100),
    Experience_Years SMALLINT NOT NULL DEFAULT 0 CHECK (Experience_Years >= 0),
    Availability_Status VARCHAR(20)
);

-- Table 15: Sponsor
CREATE TABLE IF NOT EXISTS Sponsor (
    Sponsor_ID INT PRIMARY KEY AUTO_INCREMENT,
    Sponsor_Name VARCHAR(120) NOT NULL,
    Sponsor_Type VARCHAR(50),
    Contact_Person VARCHAR(120),
    Contact_Number VARCHAR(20),
    Email_ID VARCHAR(120)
);

-- Table 16: Collection_Presentation (Associative: Collection M:N Fashion_Show)
CREATE TABLE IF NOT EXISTS Collection_Presentation (
    Collection_ID INT NOT NULL,
    Show_ID INT NOT NULL,
    Presentation_Order INT NOT NULL,
    Presentation_Theme VARCHAR(100),
    PRIMARY KEY (Collection_ID, Show_ID),
    UNIQUE (Show_ID, Presentation_Order),
    CONSTRAINT fk_cp_collection FOREIGN KEY (Collection_ID)
        REFERENCES Collection (Collection_ID)
        ON UPDATE CASCADE ON DELETE RESTRICT,
    CONSTRAINT fk_cp_show FOREIGN KEY (Show_ID)
        REFERENCES Fashion_Show (Show_ID)
        ON UPDATE CASCADE ON DELETE CASCADE
);

-- Table 17: Stylist_Assignment (Associative: Stylist M:N Fashion_Show)
CREATE TABLE IF NOT EXISTS Stylist_Assignment (
    Stylist_ID INT NOT NULL,
    Show_ID INT NOT NULL,
    Assignment_Start_Time TIME,
    Assignment_End_Time TIME,
    PRIMARY KEY (Stylist_ID, Show_ID),
    CONSTRAINT chk_stylist_times CHECK (
        Assignment_Start_Time IS NULL OR Assignment_End_Time IS NULL
        OR Assignment_Start_Time < Assignment_End_Time
    ),
    CONSTRAINT fk_sa_stylist FOREIGN KEY (Stylist_ID)
        REFERENCES Stylist (Stylist_ID)
        ON UPDATE CASCADE ON DELETE RESTRICT,
    CONSTRAINT fk_sa_show FOREIGN KEY (Show_ID)
        REFERENCES Fashion_Show (Show_ID)
        ON UPDATE CASCADE ON DELETE CASCADE
);

-- Table 18: Show_Sponsorship (Associative: Sponsor M:N Fashion_Show)
CREATE TABLE IF NOT EXISTS Show_Sponsorship (
    Sponsor_ID INT NOT NULL,
    Show_ID INT NOT NULL,
    Sponsorship_Tier VARCHAR(40),
    Sponsorship_Amount DECIMAL(12,2) NOT NULL CHECK (Sponsorship_Amount > 0),
    Contract_Date DATE,
    PRIMARY KEY (Sponsor_ID, Show_ID),
    CONSTRAINT fk_ss_sponsor FOREIGN KEY (Sponsor_ID)
        REFERENCES Sponsor (Sponsor_ID)
        ON UPDATE CASCADE ON DELETE RESTRICT,
    CONSTRAINT fk_ss_show FOREIGN KEY (Show_ID)
        REFERENCES Fashion_Show (Show_ID)
        ON UPDATE CASCADE ON DELETE CASCADE
);


-- =====================================================================
-- PHASE 3: SAMPLE DATA INSERTION (DML)
-- =====================================================================

-- 1. Fashion_Brand
INSERT IGNORE INTO Fashion_Brand (Brand_ID, Brand_Name, Founded_Year, Country, Contact_Email, Website) VALUES
(1, 'Atelier Malhotra', 2014, 'India', 'contact@atelierm.in', 'https://atelierm.in'),
(2, 'Vaani Handlooms', 2018, 'India', 'studio@vaani.co', 'https://vaani.co');

-- 2. Designer
INSERT IGNORE INTO Designer (Designer_ID, First_Name, Last_Name, Contact_Number, Email_ID, Experience_Years, Brand_ID) VALUES
(101, 'Aarav', 'Malhotra', '+91-9811122334', 'aarav@atelierm.in', 12, 1),
(102, 'Meera', 'Nair', '+91-9822233445', 'meera@vaani.co', 8, 2);

-- 3. Designer_Specialization
INSERT IGNORE INTO Designer_Specialization (Designer_ID, Specialization) VALUES
(101, 'Haute Couture'),
(101, 'Bridal Wear'),
(102, 'Sustainable Pret'),
(102, 'Handloom');

-- 4. Collection
INSERT IGNORE INTO Collection (Collection_ID, Collection_Name, Season, Year, Theme, Description, Launch_Date, Status, Designer_ID) VALUES
(401, 'Royal Dusk 2026', 'Autumn/Winter', 2026, 'Heritage Zardozi', 'Hand-embroidered bridal and evening couture', '2026-10-15', 'Ready', 101),
(402, 'Monsoon Looms', 'Spring/Summer', 2026, 'Organic Indigo', 'Natural-dyed khadi and handloom silhouettes', '2026-04-10', 'Presented', 102);

-- 5. Fabric
INSERT IGNORE INTO Fabric (Fabric_ID, Fabric_Name, Material_Type, Texture, Color, Supplier_Name, Cost_Per_Meter) VALUES
(20, 'Banarasi Brocade Silk', 'Pure Silk', 'Woven Zari', 'Crimson Gold', 'Varanasi Weaves', 2400.00),
(21, 'Kala Cotton Khadi', 'Organic Cotton', 'Matte Handspun', 'Indigo Blue', 'Kutch Artisans Coop', 850.00);

-- 6. Garment
INSERT IGNORE INTO Garment (Garment_ID, Garment_Code, Garment_Name, Garment_Type, Size, Color, Estimated_Value, Status, Collection_ID, Fabric_ID) VALUES
(301, 'GRM-RD-01', 'Zardozi Heritage Lehenga', 'Bridal Ensemble', 'M', 'Crimson', 145000.00, 'Ready', 401, 20),
(302, 'GRM-RD-02', 'Embroidered Velvet Sherwani', 'Evening Couture', 'L', 'Maroon', 98000.00, 'Ready', 401, 20),
(303, 'GRM-ML-04', 'Indigo Draped Tunic', 'Contemporary Tunic', 'S', 'Indigo', 28000.00, 'Ready', 402, 21);

-- 7. Venue
INSERT IGNORE INTO Venue (Venue_ID, Venue_Name, Street, City, State, Pincode, Capacity, Contact_Number) VALUES
(10, 'Jio World Convention Pavilion', 'Bandra Kurla Complex', 'Mumbai', 'Maharashtra', '400051', 1200, '+91-22-61234567'),
(11, 'The Imperial Ballroom', 'Janpath Lane', 'New Delhi', 'Delhi', '110001', 600, '+91-11-23341234');


-- =====================================================================
-- PHASE 3: VERIFICATION JOIN QUERIES
-- =====================================================================

-- Query 1: Fashion Brands and Their Associated Designers
SELECT b.Brand_Name, b.Country, CONCAT(d.First_Name, ' ', d.Last_Name) AS Designer_Name, d.Experience_Years
FROM Fashion_Brand b
JOIN Designer d ON b.Brand_ID = d.Brand_ID
ORDER BY b.Brand_Name;

-- Query 2: Collections, Garments, and Primary Fabrics Used
SELECT c.Collection_Name, c.Season, g.Garment_Code, g.Garment_Name, f.Fabric_Name, f.Cost_Per_Meter
FROM Collection c
JOIN Garment g ON c.Collection_ID = g.Collection_ID
JOIN Fabric f ON g.Fabric_ID = f.Fabric_ID
ORDER BY c.Collection_ID, g.Garment_Code;

-- Query 3: Fashion Shows and Hosted Venues
SELECT s.Show_Name, s.Show_Date, s.Status, v.Venue_Name, v.City, s.Expected_Audience, v.Capacity
FROM Fashion_Show s
JOIN Venue v ON s.Venue_ID = v.Venue_ID;

-- Query 4: Models, Show Segments, and Assigned Garments
SELECT fs.Show_Name, ss.Segment_Name, ma.Appearance_Order,
       CONCAT(m.First_Name, ' ', m.Last_Name) AS Model_Name,
       g.Garment_Name, ma.Walk_Status
FROM Model_Assignment ma
JOIN Model m ON ma.Model_ID = m.Model_ID
JOIN Show_Segment ss ON ma.Show_ID = ss.Show_ID AND ma.Segment_Number = ss.Segment_Number
JOIN Fashion_Show fs ON ss.Show_ID = fs.Show_ID
LEFT JOIN Garment g ON ma.Assigned_Garment_ID = g.Garment_ID
ORDER BY fs.Show_ID, ss.Sequence_Order, ma.Appearance_Order;

-- Query 5: Sponsors and Total Funding per Fashion Show
SELECT fs.Show_Name, sp.Sponsor_Name, ss.Sponsorship_Tier, ss.Sponsorship_Amount
FROM Show_Sponsorship ss
JOIN Fashion_Show fs ON ss.Show_ID = fs.Show_ID
JOIN Sponsor sp ON ss.Sponsor_ID = sp.Sponsor_ID
ORDER BY ss.Sponsorship_Amount DESC;


-- =====================================================================
-- PHASE 4: APPLIED STORED PROGRAMS IN MYSQL 8.0
-- =====================================================================

-- ---------------------------------------------------------------------
-- CATEGORY A: CURSOR PROGRAM 1 OF 2
-- Program 1: Fashion Show Venue Capacity Report (sp_venue_capacity_report)
-- ---------------------------------------------------------------------
DELIMITER //
DROP PROCEDURE IF EXISTS sp_venue_capacity_report //
CREATE PROCEDURE sp_venue_capacity_report()
BEGIN
    -- 1. Local Variable Declarations
    DECLARE v_done INT DEFAULT 0;
    DECLARE v_show_id INT;
    DECLARE v_show_name VARCHAR(120);
    DECLARE v_show_date DATE;
    DECLARE v_expected_audience INT;
    DECLARE v_venue_name VARCHAR(120);
    DECLARE v_capacity INT;
    DECLARE v_utilization_pct DECIMAL(6,2);
    DECLARE v_capacity_status VARCHAR(40);
    DECLARE v_error_msg VARCHAR(255);

    -- 2. Cursor Declaration joining Fashion_Show and Venue
    DECLARE cur_show_venue CURSOR FOR
        SELECT fs.Show_ID, fs.Show_Name, fs.Show_Date, fs.Expected_Audience, v.Venue_Name, v.Capacity
        FROM Fashion_Show fs
        INNER JOIN Venue v ON fs.Venue_ID = v.Venue_ID
        ORDER BY fs.Show_Date ASC, fs.Show_ID ASC;

    -- 3. Handler Declarations
    DECLARE CONTINUE HANDLER FOR NOT FOUND SET v_done = 1;
    DECLARE EXIT HANDLER FOR SQLEXCEPTION
    BEGIN
        GET DIAGNOSTICS CONDITION 1 v_error_msg = MESSAGE_TEXT;
        DROP TEMPORARY TABLE IF EXISTS tmp_venue_capacity_report;
        SELECT 'ERROR' AS Execution_Status, v_error_msg AS Error_Details;
    END;

    DROP TEMPORARY TABLE IF EXISTS tmp_venue_capacity_report;
    CREATE TEMPORARY TABLE tmp_venue_capacity_report (
        Show_ID INT,
        Show_Name VARCHAR(120),
        Show_Date DATE,
        Venue_Name VARCHAR(120),
        Expected_Audience INT,
        Venue_Capacity INT,
        Utilization_Percent DECIMAL(6,2),
        Capacity_Status VARCHAR(40)
    );

    OPEN cur_show_venue;
    read_loop: LOOP
        FETCH cur_show_venue INTO v_show_id, v_show_name, v_show_date, v_expected_audience, v_venue_name, v_capacity;
        IF v_done = 1 THEN
            LEAVE read_loop;
        END IF;

        IF v_capacity IS NULL OR v_capacity <= 0 THEN
            SET v_utilization_pct = 0.00;
            SET v_capacity_status = 'Invalid Capacity';
        ELSEIF v_expected_audience IS NULL THEN
            SET v_utilization_pct = 0.00;
            SET v_capacity_status = 'Pending RSVP';
        ELSE
            SET v_utilization_pct = ROUND((v_expected_audience / v_capacity) * 100, 2);
            IF v_expected_audience > v_capacity THEN
                SET v_capacity_status = 'Overcapacity';
            ELSEIF v_utilization_pct >= 85.00 THEN
                SET v_capacity_status = 'Near Full Capacity';
            ELSE
                SET v_capacity_status = 'Within Capacity';
            END IF;
        END IF;

        INSERT INTO tmp_venue_capacity_report VALUES (
            v_show_id, v_show_name, v_show_date, v_venue_name,
            v_expected_audience, v_capacity, v_utilization_pct, v_capacity_status
        );
    END LOOP;
    CLOSE cur_show_venue;

    SELECT * FROM tmp_venue_capacity_report ORDER BY Show_Date ASC, Show_ID ASC;
    DROP TEMPORARY TABLE IF EXISTS tmp_venue_capacity_report;
END //
DELIMITER ;


-- ---------------------------------------------------------------------
-- CATEGORY A: CURSOR PROGRAM 2 OF 2
-- Program 2: Collection Garment Summary (sp_collection_garment_summary)
-- ---------------------------------------------------------------------
DELIMITER //
DROP PROCEDURE IF EXISTS sp_collection_garment_summary //
CREATE PROCEDURE sp_collection_garment_summary()
BEGIN
    DECLARE v_done INT DEFAULT 0;
    DECLARE v_collection_id INT;
    DECLARE v_collection_name VARCHAR(120);
    DECLARE v_season VARCHAR(30);
    DECLARE v_status VARCHAR(20);
    DECLARE v_garment_count INT DEFAULT 0;
    DECLARE v_total_value DECIMAL(12,2) DEFAULT 0.00;
    DECLARE v_error_msg VARCHAR(255);

    DECLARE cur_collections CURSOR FOR
        SELECT Collection_ID, Collection_Name, Season, Status
        FROM Collection
        ORDER BY Collection_ID ASC;

    DECLARE CONTINUE HANDLER FOR NOT FOUND SET v_done = 1;
    DECLARE EXIT HANDLER FOR SQLEXCEPTION
    BEGIN
        GET DIAGNOSTICS CONDITION 1 v_error_msg = MESSAGE_TEXT;
        DROP TEMPORARY TABLE IF EXISTS tmp_collection_summary;
        SELECT 'ERROR' AS Execution_Status, v_error_msg AS Error_Details;
    END;

    DROP TEMPORARY TABLE IF EXISTS tmp_collection_summary;
    CREATE TEMPORARY TABLE tmp_collection_summary (
        Collection_ID INT,
        Collection_Name VARCHAR(120),
        Season VARCHAR(30),
        Collection_Status VARCHAR(20),
        Total_Garments INT,
        Combined_Estimated_Value DECIMAL(12,2)
    );

    OPEN cur_collections;
    collection_loop: LOOP
        FETCH cur_collections INTO v_collection_id, v_collection_name, v_season, v_status;
        IF v_done = 1 THEN
            LEAVE collection_loop;
        END IF;

        SELECT COUNT(Garment_ID), IFNULL(SUM(Estimated_Value), 0.00)
        INTO v_garment_count, v_total_value
        FROM Garment
        WHERE Collection_ID = v_collection_id;

        INSERT INTO tmp_collection_summary VALUES (
            v_collection_id, v_collection_name, v_season, v_status,
            v_garment_count, v_total_value
        );
    END LOOP;
    CLOSE cur_collections;

    SELECT * FROM tmp_collection_summary ORDER BY Collection_ID ASC;
    DROP TEMPORARY TABLE IF EXISTS tmp_collection_summary;
END //
DELIMITER ;


-- ---------------------------------------------------------------------
-- CATEGORY B: STORED PROCEDURE 1 OF 2
-- Program 3: Update Collection Status (sp_update_collection_status)
-- ---------------------------------------------------------------------
DELIMITER //
DROP PROCEDURE IF EXISTS sp_update_collection_status //
CREATE PROCEDURE sp_update_collection_status(
    IN p_collection_id INT,
    IN p_new_status VARCHAR(20),
    OUT p_result_message VARCHAR(255)
)
proc_block: BEGIN
    DECLARE v_exists INT DEFAULT 0;
    DECLARE v_current_status VARCHAR(20);
    DECLARE v_collection_name VARCHAR(120);
    DECLARE v_sql_error VARCHAR(255);

    DECLARE EXIT HANDLER FOR SQLEXCEPTION
    BEGIN
        GET DIAGNOSTICS CONDITION 1 v_sql_error = MESSAGE_TEXT;
        SET p_result_message = CONCAT('FAILURE: Database error - ', v_sql_error);
    END;

    -- 1. Validate NULL inputs
    IF p_collection_id IS NULL OR p_new_status IS NULL THEN
        SET p_result_message = 'FAILURE: Collection_ID and new status cannot be NULL.';
        LEAVE proc_block;
    END IF;

    -- 2. Validate status against Phase 3 CHECK constraint values
    IF p_new_status NOT IN ('Draft', 'Ready', 'Presented', 'Archived') THEN
        SET p_result_message = CONCAT('FAILURE: Invalid status "', p_new_status,
            '". Permitted values: Draft, Ready, Presented, Archived.');
        LEAVE proc_block;
    END IF;

    -- 3. Check whether Collection_ID exists
    SELECT COUNT(*) INTO v_exists FROM Collection WHERE Collection_ID = p_collection_id;
    IF v_exists = 0 THEN
        SET p_result_message = CONCAT('FAILURE: Collection_ID ', p_collection_id, ' does not exist.');
        LEAVE proc_block;
    END IF;

    -- 4. Retrieve current record details and check for redundant update
    SELECT Collection_Name, Status INTO v_collection_name, v_current_status
    FROM Collection WHERE Collection_ID = p_collection_id;

    IF v_current_status = p_new_status THEN
        SET p_result_message = CONCAT('INFO: Collection "', v_collection_name, '" (ID: ',
            p_collection_id, ') is already in status "', p_new_status, '".');
        LEAVE proc_block;
    END IF;

    UPDATE Collection SET Status = p_new_status WHERE Collection_ID = p_collection_id;
    SET p_result_message = CONCAT('SUCCESS: Collection "', v_collection_name, '" (ID: ',
        p_collection_id, ') status updated from "', v_current_status, '" to "', p_new_status, '".');
END proc_block //
DELIMITER ;


-- ---------------------------------------------------------------------
-- CATEGORY B: STORED PROCEDURE 2 OF 2
-- Program 4: Show Sponsorship Summary (sp_show_sponsorship_summary)
-- ---------------------------------------------------------------------
DELIMITER //
DROP PROCEDURE IF EXISTS sp_show_sponsorship_summary //
CREATE PROCEDURE sp_show_sponsorship_summary(
    IN p_show_id INT,
    OUT p_sponsor_count INT,
    OUT p_total_amount DECIMAL(14,2),
    OUT p_status_message VARCHAR(255)
)
proc_block: BEGIN
    DECLARE v_show_exists INT DEFAULT 0;
    DECLARE v_show_name VARCHAR(120);
    DECLARE v_sql_error VARCHAR(255);

    DECLARE EXIT HANDLER FOR SQLEXCEPTION
    BEGIN
        GET DIAGNOSTICS CONDITION 1 v_sql_error = MESSAGE_TEXT;
        SET p_sponsor_count = 0;
        SET p_total_amount = 0.00;
        SET p_status_message = CONCAT('ERROR: SQL exception occurred - ', v_sql_error);
    END;

    SET p_sponsor_count = 0;
    SET p_total_amount = 0.00;

    IF p_show_id IS NULL THEN
        SET p_status_message = 'FAILURE: Show_ID input parameter cannot be NULL.';
        LEAVE proc_block;
    END IF;

    SELECT COUNT(*) INTO v_show_exists FROM Fashion_Show WHERE Show_ID = p_show_id;
    IF v_show_exists = 0 THEN
        SET p_status_message = CONCAT('FAILURE: Fashion Show ID ', p_show_id, ' does not exist.');
        LEAVE proc_block;
    END IF;

    SELECT Show_Name INTO v_show_name FROM Fashion_Show WHERE Show_ID = p_show_id;

    SELECT COUNT(Sponsor_ID), IFNULL(SUM(Sponsorship_Amount), 0.00)
    INTO p_sponsor_count, p_total_amount
    FROM Show_Sponsorship
    WHERE Show_ID = p_show_id;

    IF p_sponsor_count = 0 THEN
        SET p_status_message = CONCAT('INFO: Show "', v_show_name, '" (ID: ', p_show_id,
            ') currently has no sponsorship records.');
    ELSE
        SET p_status_message = CONCAT('SUCCESS: Sponsorship summary generated for "',
            v_show_name, '" (ID: ', p_show_id, ').');
    END IF;
END proc_block //
DELIMITER ;


-- ---------------------------------------------------------------------
-- CATEGORY C: USER-DEFINED FUNCTION 1 OF 2
-- Program 5: Count Garments in a Collection (fn_count_collection_garments)
-- ---------------------------------------------------------------------
DELIMITER //
DROP FUNCTION IF EXISTS fn_count_collection_garments //
CREATE FUNCTION fn_count_collection_garments(p_collection_id INT)
RETURNS INT
NOT DETERMINISTIC
READS SQL DATA
BEGIN
    DECLARE v_garment_count INT DEFAULT 0;
    DECLARE CONTINUE HANDLER FOR SQLEXCEPTION
    BEGIN
        SET v_garment_count = 0;
    END;

    IF p_collection_id IS NULL THEN
        RETURN 0;
    END IF;

    SELECT COUNT(*) INTO v_garment_count
    FROM Garment
    WHERE Collection_ID = p_collection_id;

    RETURN IFNULL(v_garment_count, 0);
END //
DELIMITER ;


-- ---------------------------------------------------------------------
-- CATEGORY C: USER-DEFINED FUNCTION 2 OF 2
-- Program 6: Calculate Collection Estimated Value (fn_collection_estimated_value)
-- ---------------------------------------------------------------------
DELIMITER //
DROP FUNCTION IF EXISTS fn_collection_estimated_value //
CREATE FUNCTION fn_collection_estimated_value(p_collection_id INT)
RETURNS DECIMAL(12,2)
NOT DETERMINISTIC
READS SQL DATA
BEGIN
    DECLARE v_total_value DECIMAL(12,2) DEFAULT 0.00;
    DECLARE CONTINUE HANDLER FOR SQLEXCEPTION
    BEGIN
        SET v_total_value = 0.00;
    END;

    IF p_collection_id IS NULL THEN
        RETURN 0.00;
    END IF;

    SELECT IFNULL(SUM(Estimated_Value), 0.00) INTO v_total_value
    FROM Garment
    WHERE Collection_ID = p_collection_id;

    RETURN IFNULL(v_total_value, 0.00);
END //
DELIMITER ;


-- ---------------------------------------------------------------------
-- CATEGORY D: TRIGGER PROGRAM 1 OF 2
-- Program 7: Validate New Garment (trg_before_insert_garment)
-- ---------------------------------------------------------------------
DELIMITER //
DROP TRIGGER IF EXISTS trg_before_insert_garment //
CREATE TRIGGER trg_before_insert_garment
BEFORE INSERT ON Garment
FOR EACH ROW
BEGIN
    IF NEW.Garment_Code IS NULL OR TRIM(NEW.Garment_Code) = '' THEN
        SIGNAL SQLSTATE '45000'
            SET MESSAGE_TEXT = 'Trigger Error: Garment_Code cannot be empty or blank.';
    END IF;

    IF NEW.Garment_Name IS NULL OR TRIM(NEW.Garment_Name) = '' THEN
        SIGNAL SQLSTATE '45000'
            SET MESSAGE_TEXT = 'Trigger Error: Garment_Name cannot be empty or blank.';
    END IF;

    IF NEW.Estimated_Value IS NOT NULL AND NEW.Estimated_Value < 0 THEN
        SIGNAL SQLSTATE '45000'
            SET MESSAGE_TEXT = 'Trigger Error: Estimated_Value cannot be negative.';
    END IF;

    IF NEW.Status IS NULL OR NEW.Status NOT IN ('Sample', 'Ready', 'Alteration', 'Retired') THEN
        SIGNAL SQLSTATE '45000'
            SET MESSAGE_TEXT = 'Trigger Error: Invalid Garment Status. Allowed: Sample, Ready, Alteration, Retired.';
    END IF;
END //
DELIMITER ;


-- ---------------------------------------------------------------------
-- CATEGORY D: TRIGGER PROGRAM 2 OF 2
-- Program 8: Validate Model Assignment Update (trg_before_update_model_assignment)
-- ---------------------------------------------------------------------
DELIMITER //
DROP TRIGGER IF EXISTS trg_before_update_model_assignment //
CREATE TRIGGER trg_before_update_model_assignment
BEFORE UPDATE ON Model_Assignment
FOR EACH ROW
BEGIN
    DECLARE v_garment_collection_id INT;
    DECLARE v_is_presented INT DEFAULT 0;

    IF NEW.Walk_Status IS NULL OR NEW.Walk_Status NOT IN ('Scheduled', 'Confirmed', 'Completed', 'Withdrawn') THEN
        SIGNAL SQLSTATE '45000'
            SET MESSAGE_TEXT = 'Trigger Error: Invalid Walk_Status. Allowed: Scheduled, Confirmed, Completed, Withdrawn.';
    END IF;

    IF NEW.Assigned_Garment_ID IS NOT NULL AND (
        OLD.Assigned_Garment_ID IS NULL OR
        NEW.Assigned_Garment_ID <> OLD.Assigned_Garment_ID OR
        NEW.Show_ID <> OLD.Show_ID
    ) THEN
        SELECT Collection_ID INTO v_garment_collection_id
        FROM Garment
        WHERE Garment_ID = NEW.Assigned_Garment_ID;

        SELECT COUNT(*) INTO v_is_presented
        FROM Collection_Presentation
        WHERE Collection_ID = v_garment_collection_id
          AND Show_ID = NEW.Show_ID;

        IF v_is_presented = 0 THEN
            SIGNAL SQLSTATE '45000'
                SET MESSAGE_TEXT = 'Trigger Error: Assigned garment belongs to a collection not presented in this fashion show.';
        END IF;
    END IF;
END //
DELIMITER ;


-- =====================================================================
-- PHASE 4: TEST DATA SETUP & EXECUTION VERIFICATION SCRIPTS
-- =====================================================================

-- Test Data Setup for Phase 4 Stored Programs
INSERT IGNORE INTO Fashion_Show (
    Show_ID, Show_Name, Show_Date, Start_Time, End_Time, Show_Type, Status, Expected_Audience, Venue_ID
) VALUES
(501, 'Mumbai Couture Week Finale', '2026-10-15', '18:00:00', '21:30:00', 'Couture Finale', 'Confirmed', 1050, 10),
(502, 'Delhi Handloom Preview', '2026-11-05', '17:00:00', '20:00:00', 'Seasonal Preview', 'Planned', 420, 11);

INSERT IGNORE INTO Collection (
    Collection_ID, Collection_Name, Season, Year, Theme, Description, Launch_Date, Status, Designer_ID
) VALUES
(403, 'Winter Zari Capsule', 'Autumn/Winter', 2026, 'Metallic Weaves', 'Capsule preview', '2026-12-01', 'Draft', 101);

INSERT IGNORE INTO Sponsor (Sponsor_ID, Sponsor_Name, Sponsor_Type, Contact_Person, Contact_Number, Email_ID) VALUES
(1, 'Maison Luxe India', 'Title Sponsor', 'Rohan Kapoor', '+91-9820011223', 'rohan@maisonluxe.in'),
(2, 'Deccan Heritage Bank', 'Associate Sponsor', 'Ananya Rao', '+91-9820044556', 'ananya@deccanbank.in');

INSERT IGNORE INTO Show_Sponsorship (Sponsor_ID, Show_ID, Sponsorship_Tier, Sponsorship_Amount, Contract_Date) VALUES
(1, 501, 'Platinum', 1000000.00, '2026-08-15'),
(2, 501, 'Gold', 500000.00, '2026-09-01');

INSERT IGNORE INTO Show_Segment (Show_ID, Segment_Number, Segment_Name, Theme, Start_Time, End_Time, Sequence_Order) VALUES
(501, 1, 'Grand Bridal Finale', 'Heritage Zardozi', '20:00:00', '21:15:00', 1);

INSERT IGNORE INTO Collection_Presentation (Collection_ID, Show_ID, Presentation_Order, Presentation_Theme) VALUES
(401, 501, 1, 'Royal Dusk Showcase');

INSERT IGNORE INTO Model (Model_ID, First_Name, Last_Name, Contact_Number, Email_ID, Height, Bust, Waist, Hip, Availability_Status) VALUES
(201, 'Kavya', 'Sen', '+91-9833311223', 'kavya.sen@runway.in', 178.00, 84.00, 62.00, 89.00, 'Available');

INSERT IGNORE INTO Model_Assignment (Assignment_ID, Model_ID, Show_ID, Segment_Number, Appearance_Order, Assigned_Garment_ID, Walk_Status, Notes) VALUES
(1, 201, 501, 1, 1, 301, 'Scheduled', 'Opening walk');

-- Execute Program 1 (Cursor)
CALL sp_venue_capacity_report();

-- Execute Program 2 (Cursor)
CALL sp_collection_garment_summary();

-- Execute Program 3 (Stored Procedure)
CALL sp_update_collection_status(401, 'Presented', @status_msg);
SELECT @status_msg AS Case_A_Outcome;
CALL sp_update_collection_status(401, 'SoldOut', @status_msg);
SELECT @status_msg AS Case_B_Outcome;
CALL sp_update_collection_status(999, 'Ready', @status_msg);
SELECT @status_msg AS Case_C_Outcome;

-- Execute Program 4 (Stored Procedure)
CALL sp_show_sponsorship_summary(501, @cnt, @amt, @msg);
SELECT @cnt AS Sponsor_Count, @amt AS Total_Sponsorship_Amount, @msg AS Summary_Message;
CALL sp_show_sponsorship_summary(502, @cnt, @amt, @msg);
SELECT @cnt AS Sponsor_Count, @amt AS Total_Sponsorship_Amount, @msg AS Summary_Message;
CALL sp_show_sponsorship_summary(999, @cnt, @amt, @msg);
SELECT @cnt AS Sponsor_Count, @amt AS Total_Sponsorship_Amount, @msg AS Summary_Message;

-- Execute Program 5 & 6 (User-Defined Functions)
SELECT
    c.Collection_ID,
    c.Collection_Name,
    fn_count_collection_garments(c.Collection_ID) AS Total_Garments,
    fn_collection_estimated_value(c.Collection_ID) AS Total_Estimated_Value
FROM Collection c
ORDER BY Total_Estimated_Value DESC;

-- Test Program 7 (Trigger: Valid Insert)
INSERT INTO Garment (Garment_ID, Garment_Code, Garment_Name, Garment_Type, Size, Color, Estimated_Value, Status, Collection_ID, Fabric_ID)
VALUES (304, 'GRM-RD-03', 'Zari Dupatta Ensemble', 'Couture Dupatta', 'Free', 'Gold', 42000.00, 'Sample', 401, 20);

-- Test Program 8 (Trigger: Valid Update)
UPDATE Model_Assignment
SET Assigned_Garment_ID = 302, Walk_Status = 'Confirmed'
WHERE Assignment_ID = 1;

-- Verify Installed Metadata
SHOW PROCEDURE STATUS WHERE Db = DATABASE();
SHOW FUNCTION STATUS WHERE Db = DATABASE();
SHOW TRIGGERS;
