-- =============================================================================
-- EVENT PLANNER DATABASE SYSTEM
-- =============================================================================
-- Author: Database Design Portfolio Project
-- Version: 1.0
-- Description: Comprehensive Event Management Platform Database
-- Features: 3NF Normalization, Stored Procedures, Triggers, Complex Queries
-- =============================================================================

-- =============================================================================
-- SECTION 1: DATABASE SETUP
-- =============================================================================

-- Drop database if exists (for clean setup)
DROP DATABASE IF EXISTS event_planner_db;

-- Create database with UTF-8 support
CREATE DATABASE event_planner_db 
    CHARACTER SET utf8mb4 
    COLLATE utf8mb4_unicode_ci;

USE event_planner_db;

-- =============================================================================
-- SECTION 2: TABLE CREATION WITH CONSTRAINTS
-- =============================================================================

-- -----------------------------------------------------------------------------
-- 2.1 USER TABLE
-- Stores client and admin information
-- -----------------------------------------------------------------------------
CREATE TABLE User (
    user_id             INT PRIMARY KEY AUTO_INCREMENT,
    first_name          VARCHAR(50) NOT NULL,
    last_name           VARCHAR(50) NOT NULL,
    email               VARCHAR(100) NOT NULL UNIQUE,
    password_hash       VARCHAR(255) NOT NULL,
    phone               VARCHAR(20),
    address             VARCHAR(255),
    city                VARCHAR(50),
    country             VARCHAR(50) DEFAULT 'USA',
    role                ENUM('Admin', 'Client', 'Staff') DEFAULT 'Client',
    status              ENUM('Active', 'Inactive', 'Suspended') DEFAULT 'Active',
    created_at          TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    updated_at          TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
    deleted_at          TIMESTAMP NULL DEFAULT NULL,
    
    INDEX idx_user_email (email),
    INDEX idx_user_role (role),
    INDEX idx_user_status (status)
) ENGINE=InnoDB COMMENT='Stores user information for clients, admins, and staff';

-- -----------------------------------------------------------------------------
-- 2.2 VENUE TABLE
-- Stores venue information for events
-- -----------------------------------------------------------------------------
CREATE TABLE Venue (
    venue_id            INT PRIMARY KEY AUTO_INCREMENT,
    venue_name          VARCHAR(100) NOT NULL,
    description         TEXT,
    address             VARCHAR(255) NOT NULL,
    city                VARCHAR(50) NOT NULL,
    state               VARCHAR(50),
    country             VARCHAR(50) DEFAULT 'USA',
    capacity            INT NOT NULL CHECK (capacity > 0),
    price_per_day       DECIMAL(12, 2) NOT NULL CHECK (price_per_day >= 0),
    amenities           JSON,
    contact_person      VARCHAR(100),
    contact_phone       VARCHAR(20),
    contact_email       VARCHAR(100),
    status              ENUM('Available', 'Maintenance', 'Closed') DEFAULT 'Available',
    created_at          TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    updated_at          TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
    deleted_at          TIMESTAMP NULL DEFAULT NULL,
    
    INDEX idx_venue_city (city),
    INDEX idx_venue_capacity (capacity),
    INDEX idx_venue_status (status)
) ENGINE=InnoDB COMMENT='Stores venue details for event bookings';

-- -----------------------------------------------------------------------------
-- 2.3 VENDOR TABLE
-- Stores vendor/service provider information
-- -----------------------------------------------------------------------------
CREATE TABLE Vendor (
    vendor_id           INT PRIMARY KEY AUTO_INCREMENT,
    vendor_name         VARCHAR(100) NOT NULL,
    business_type       ENUM('Catering', 'Photography', 'Decoration', 'Music', 'Transportation', 'Security', 'Other') NOT NULL,
    description         TEXT,
    contact_person      VARCHAR(100),
    email               VARCHAR(100) NOT NULL,
    phone               VARCHAR(20) NOT NULL,
    address             VARCHAR(255),
    city                VARCHAR(50),
    rating              DECIMAL(2, 1) DEFAULT 0.0 CHECK (rating >= 0 AND rating <= 5),
    pricing_tier        ENUM('Budget', 'Standard', 'Premium', 'Luxury') DEFAULT 'Standard',
    status              ENUM('Active', 'Inactive', 'Blacklisted') DEFAULT 'Active',
    created_at          TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    updated_at          TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
    deleted_at          TIMESTAMP NULL DEFAULT NULL,
    
    INDEX idx_vendor_type (business_type),
    INDEX idx_vendor_rating (rating),
    INDEX idx_vendor_city (city),
    INDEX idx_vendor_status (status)
) ENGINE=InnoDB COMMENT='Stores vendor and service provider information';

-- -----------------------------------------------------------------------------
-- 2.4 SERVICE TABLE
-- Stores services offered by vendors
-- -----------------------------------------------------------------------------
CREATE TABLE Service (
    service_id          INT PRIMARY KEY AUTO_INCREMENT,
    vendor_id           INT NOT NULL,
    service_name        VARCHAR(100) NOT NULL,
    description         TEXT,
    base_price          DECIMAL(12, 2) NOT NULL CHECK (base_price >= 0),
    price_type          ENUM('Fixed', 'Per Hour', 'Per Person', 'Per Day') DEFAULT 'Fixed',
    min_quantity        INT DEFAULT 1 CHECK (min_quantity >= 1),
    max_quantity        INT,
    is_active           BOOLEAN DEFAULT TRUE,
    created_at          TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    updated_at          TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
    
    FOREIGN KEY (vendor_id) REFERENCES Vendor(vendor_id)
        ON DELETE CASCADE
        ON UPDATE CASCADE,
    
    INDEX idx_service_vendor (vendor_id),
    INDEX idx_service_active (is_active)
) ENGINE=InnoDB COMMENT='Stores services offered by vendors';

-- -----------------------------------------------------------------------------
-- 2.5 EVENT TABLE
-- Stores event information
-- -----------------------------------------------------------------------------
CREATE TABLE Event (
    event_id            INT PRIMARY KEY AUTO_INCREMENT,
    client_id           INT NOT NULL,
    venue_id            INT,
    event_name          VARCHAR(150) NOT NULL,
    event_type          ENUM('Wedding', 'Corporate', 'Birthday', 'Conference', 'Concert', 'Party', 'Other') NOT NULL,
    description         TEXT,
    event_date          DATE NOT NULL,
    start_time          TIME,
    end_time            TIME,
    expected_guests     INT CHECK (expected_guests > 0),
    actual_guests       INT CHECK (actual_guests >= 0),
    budget              DECIMAL(15, 2) CHECK (budget >= 0),
    total_cost          DECIMAL(15, 2) DEFAULT 0 CHECK (total_cost >= 0),
    status              ENUM('Planning', 'Confirmed', 'In Progress', 'Completed', 'Cancelled') DEFAULT 'Planning',
    special_requests    TEXT,
    created_at          TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    updated_at          TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
    deleted_at          TIMESTAMP NULL DEFAULT NULL,
    
    FOREIGN KEY (client_id) REFERENCES User(user_id)
        ON DELETE RESTRICT
        ON UPDATE CASCADE,
    FOREIGN KEY (venue_id) REFERENCES Venue(venue_id)
        ON DELETE SET NULL
        ON UPDATE CASCADE,
    
    INDEX idx_event_date (event_date),
    INDEX idx_event_client (client_id),
    INDEX idx_event_venue (venue_id),
    INDEX idx_event_status (status),
    INDEX idx_event_type (event_type),
    INDEX idx_event_date_status (event_date, status)
) ENGINE=InnoDB COMMENT='Stores event details and planning information';

-- -----------------------------------------------------------------------------
-- 2.6 EVENT_SERVICE TABLE (Junction Table for M:N Relationship)
-- Links events with services
-- -----------------------------------------------------------------------------
CREATE TABLE Event_Service (
    event_service_id    INT PRIMARY KEY AUTO_INCREMENT,
    event_id            INT NOT NULL,
    service_id          INT NOT NULL,
    quantity            INT NOT NULL DEFAULT 1 CHECK (quantity > 0),
    unit_price          DECIMAL(12, 2) NOT NULL CHECK (unit_price >= 0),
    total_price         DECIMAL(12, 2) NOT NULL CHECK (total_price >= 0),
    special_instructions TEXT,
    status              ENUM('Pending', 'Confirmed', 'Delivered', 'Cancelled') DEFAULT 'Pending',
    created_at          TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    updated_at          TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
    
    FOREIGN KEY (event_id) REFERENCES Event(event_id)
        ON DELETE CASCADE
        ON UPDATE CASCADE,
    FOREIGN KEY (service_id) REFERENCES Service(service_id)
        ON DELETE RESTRICT
        ON UPDATE CASCADE,
    
    UNIQUE KEY uk_event_service (event_id, service_id),
    INDEX idx_eventservice_event (event_id),
    INDEX idx_eventservice_service (service_id),
    INDEX idx_eventservice_status (status)
) ENGINE=InnoDB COMMENT='Junction table linking events with services (M:N relationship)';

-- -----------------------------------------------------------------------------
-- 2.7 BOOKING TABLE
-- Stores booking transactions
-- -----------------------------------------------------------------------------
CREATE TABLE Booking (
    booking_id          INT PRIMARY KEY AUTO_INCREMENT,
    event_id            INT NOT NULL UNIQUE,
    venue_id            INT NOT NULL,
    booking_date        TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    event_date          DATE NOT NULL,
    venue_cost          DECIMAL(12, 2) NOT NULL CHECK (venue_cost >= 0),
    services_cost       DECIMAL(12, 2) DEFAULT 0 CHECK (services_cost >= 0),
    total_amount        DECIMAL(12, 2) NOT NULL CHECK (total_amount >= 0),
    discount_amount     DECIMAL(12, 2) DEFAULT 0 CHECK (discount_amount >= 0),
    final_amount        DECIMAL(12, 2) NOT NULL CHECK (final_amount >= 0),
    booking_status      ENUM('Pending', 'Confirmed', 'Cancelled', 'Completed') DEFAULT 'Pending',
    payment_status      ENUM('Unpaid', 'Partial', 'Paid', 'Refunded') DEFAULT 'Unpaid',
    confirmed_by        INT,
    confirmed_at        TIMESTAMP NULL,
    cancelled_by        INT,
    cancelled_at        TIMESTAMP NULL,
    cancellation_reason TEXT,
    notes               TEXT,
    created_at          TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    updated_at          TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
    
    FOREIGN KEY (event_id) REFERENCES Event(event_id)
        ON DELETE CASCADE
        ON UPDATE CASCADE,
    FOREIGN KEY (venue_id) REFERENCES Venue(venue_id)
        ON DELETE RESTRICT
        ON UPDATE CASCADE,
    FOREIGN KEY (confirmed_by) REFERENCES User(user_id)
        ON DELETE SET NULL
        ON UPDATE CASCADE,
    FOREIGN KEY (cancelled_by) REFERENCES User(user_id)
        ON DELETE SET NULL
        ON UPDATE CASCADE,
    
    INDEX idx_booking_status (booking_status),
    INDEX idx_booking_payment (payment_status),
    INDEX idx_booking_event_date (event_date),
    INDEX idx_booking_venue_date (venue_id, event_date),
    INDEX idx_booking_created (created_at)
) ENGINE=InnoDB COMMENT='Stores booking transactions and payment tracking';

-- -----------------------------------------------------------------------------
-- 2.8 PAYMENT TABLE
-- Stores payment records
-- -----------------------------------------------------------------------------
CREATE TABLE Payment (
    payment_id          INT PRIMARY KEY AUTO_INCREMENT,
    booking_id          INT NOT NULL,
    amount              DECIMAL(12, 2) NOT NULL CHECK (amount > 0),
    payment_method      ENUM('Credit Card', 'Debit Card', 'Bank Transfer', 'Cash', 'Check', 'Online') NOT NULL,
    payment_type        ENUM('Deposit', 'Installment', 'Full Payment', 'Refund') NOT NULL,
    transaction_id      VARCHAR(100),
    payment_date        TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    status              ENUM('Pending', 'Completed', 'Failed', 'Refunded') DEFAULT 'Pending',
    processed_by        INT,
    notes               TEXT,
    created_at          TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    
    FOREIGN KEY (booking_id) REFERENCES Booking(booking_id)
        ON DELETE RESTRICT
        ON UPDATE CASCADE,
    FOREIGN KEY (processed_by) REFERENCES User(user_id)
        ON DELETE SET NULL
        ON UPDATE CASCADE,
    
    INDEX idx_payment_booking (booking_id),
    INDEX idx_payment_date (payment_date),
    INDEX idx_payment_status (status),
    INDEX idx_payment_method (payment_method)
) ENGINE=InnoDB COMMENT='Stores payment transaction records';

-- -----------------------------------------------------------------------------
-- 2.9 STAFF TABLE
-- Stores staff information
-- -----------------------------------------------------------------------------
CREATE TABLE Staff (
    staff_id            INT PRIMARY KEY AUTO_INCREMENT,
    user_id             INT NOT NULL UNIQUE,
    employee_code       VARCHAR(20) NOT NULL UNIQUE,
    department          ENUM('Management', 'Operations', 'Marketing', 'Finance', 'Support') NOT NULL,
    position            VARCHAR(50) NOT NULL,
    hire_date           DATE NOT NULL,
    hourly_rate         DECIMAL(8, 2) CHECK (hourly_rate >= 0),
    specialization      VARCHAR(100),
    availability        JSON,
    is_active           BOOLEAN DEFAULT TRUE,
    created_at          TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    updated_at          TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
    
    FOREIGN KEY (user_id) REFERENCES User(user_id)
        ON DELETE CASCADE
        ON UPDATE CASCADE,
    
    INDEX idx_staff_dept (department),
    INDEX idx_staff_active (is_active),
    INDEX idx_staff_position (position)
) ENGINE=InnoDB COMMENT='Stores staff member details linked to users';

-- -----------------------------------------------------------------------------
-- 2.10 EVENT_STAFF TABLE (Junction Table for M:N Relationship)
-- Assigns staff to events
-- -----------------------------------------------------------------------------
CREATE TABLE Event_Staff (
    event_staff_id      INT PRIMARY KEY AUTO_INCREMENT,
    event_id            INT NOT NULL,
    staff_id            INT NOT NULL,
    role_assigned       VARCHAR(50) NOT NULL,
    assigned_hours      DECIMAL(5, 2) DEFAULT 0 CHECK (assigned_hours >= 0),
    hourly_rate         DECIMAL(8, 2) NOT NULL CHECK (hourly_rate >= 0),
    total_cost          DECIMAL(10, 2) GENERATED ALWAYS AS (assigned_hours * hourly_rate) STORED,
    assignment_date     TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    status              ENUM('Assigned', 'Confirmed', 'Completed', 'Cancelled') DEFAULT 'Assigned',
    notes               TEXT,
    
    FOREIGN KEY (event_id) REFERENCES Event(event_id)
        ON DELETE CASCADE
        ON UPDATE CASCADE,
    FOREIGN KEY (staff_id) REFERENCES Staff(staff_id)
        ON DELETE CASCADE
        ON UPDATE CASCADE,
    
    UNIQUE KEY uk_event_staff (event_id, staff_id),
    INDEX idx_eventstaff_event (event_id),
    INDEX idx_eventstaff_staff (staff_id),
    INDEX idx_eventstaff_status (status)
) ENGINE=InnoDB COMMENT='Junction table assigning staff to events (M:N relationship)';

-- -----------------------------------------------------------------------------
-- 2.11 REVIEW TABLE
-- Stores client reviews and feedback
-- -----------------------------------------------------------------------------
CREATE TABLE Review (
    review_id           INT PRIMARY KEY AUTO_INCREMENT,
    event_id            INT NOT NULL,
    client_id           INT NOT NULL,
    vendor_id           INT,
    venue_id            INT,
    overall_rating      INT NOT NULL CHECK (overall_rating >= 1 AND overall_rating <= 5),
    venue_rating        INT CHECK (venue_rating >= 1 AND venue_rating <= 5),
    vendor_rating       INT CHECK (vendor_rating >= 1 AND vendor_rating <= 5),
    service_rating      INT CHECK (service_rating >= 1 AND service_rating <= 5),
    staff_rating        INT CHECK (staff_rating >= 1 AND staff_rating <= 5),
    review_title        VARCHAR(150),
    review_text         TEXT,
    would_recommend     BOOLEAN DEFAULT TRUE,
    is_public           BOOLEAN DEFAULT TRUE,
    admin_response      TEXT,
    response_date       TIMESTAMP NULL,
    created_at          TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    updated_at          TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
    
    FOREIGN KEY (event_id) REFERENCES Event(event_id)
        ON DELETE CASCADE
        ON UPDATE CASCADE,
    FOREIGN KEY (client_id) REFERENCES User(user_id)
        ON DELETE CASCADE
        ON UPDATE CASCADE,
    FOREIGN KEY (vendor_id) REFERENCES Vendor(vendor_id)
        ON DELETE SET NULL
        ON UPDATE CASCADE,
    FOREIGN KEY (venue_id) REFERENCES Venue(venue_id)
        ON DELETE SET NULL
        ON UPDATE CASCADE,
    
    INDEX idx_review_event (event_id),
    INDEX idx_review_client (client_id),
    INDEX idx_review_vendor (vendor_id),
    INDEX idx_review_rating (overall_rating),
    INDEX idx_review_created (created_at)
) ENGINE=InnoDB COMMENT='Stores client reviews and feedback for events, venues, and vendors';

-- -----------------------------------------------------------------------------
-- 2.12 AUDIT_LOG TABLE
-- Tracks all important changes for audit purposes
-- -----------------------------------------------------------------------------
CREATE TABLE Audit_Log (
    audit_id            INT PRIMARY KEY AUTO_INCREMENT,
    table_name          VARCHAR(50) NOT NULL,
    record_id           INT NOT NULL,
    action              ENUM('INSERT', 'UPDATE', 'DELETE', 'CANCEL') NOT NULL,
    old_values          JSON,
    new_values          JSON,
    performed_by        INT,
    performed_at        TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    ip_address          VARCHAR(45),
    user_agent          VARCHAR(255),
    
    INDEX idx_audit_table (table_name),
    INDEX idx_audit_record (record_id),
    INDEX idx_audit_action (action),
    INDEX idx_audit_date (performed_at),
    INDEX idx_audit_user (performed_by)
) ENGINE=InnoDB COMMENT='Audit trail for tracking all database modifications';

-- -----------------------------------------------------------------------------
-- 2.13 VENUE_AVAILABILITY TABLE
-- Tracks venue availability to prevent double booking
-- -----------------------------------------------------------------------------
CREATE TABLE Venue_Availability (
    availability_id     INT PRIMARY KEY AUTO_INCREMENT,
    venue_id            INT NOT NULL,
    availability_date   DATE NOT NULL,
    is_available        BOOLEAN DEFAULT TRUE,
    reason              VARCHAR(100),
    created_at          TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    
    FOREIGN KEY (venue_id) REFERENCES Venue(venue_id)
        ON DELETE CASCADE
        ON UPDATE CASCADE,
    
    UNIQUE KEY uk_venue_date (venue_id, availability_date),
    INDEX idx_avail_venue (venue_id),
    INDEX idx_avail_date (availability_date)
) ENGINE=InnoDB COMMENT='Tracks venue availability for preventing double bookings';

-- =============================================================================
-- SECTION 3: INDEXES FOR PERFORMANCE OPTIMIZATION
-- =============================================================================

-- Composite index for booking queries by date and status
CREATE INDEX idx_event_date_status ON Event(event_date, status);

-- Composite index for venue booking conflicts
CREATE INDEX idx_booking_venue_date_status ON Booking(venue_id, event_date, booking_status);

-- Index for revenue reports
CREATE INDEX idx_payment_date_status ON Payment(payment_date, status);

-- Index for vendor performance queries
CREATE INDEX idx_eventservice_service_status ON Event_Service(service_id, status);

-- Index for client spending analysis
CREATE INDEX idx_booking_client_amount ON Booking(final_amount, booking_status);

-- Full-text index for search functionality
CREATE FULLTEXT INDEX idx_event_name_desc ON Event(event_name, description);
CREATE FULLTEXT INDEX idx_venue_name_desc ON Venue(venue_name, description);

-- =============================================================================
-- SECTION 4: STORED PROCEDURES
-- =============================================================================

DELIMITER //

-- -----------------------------------------------------------------------------
-- 4.1 SP: Create New Event Booking
-- Creates a complete booking with event, booking record, and initial payment
-- -----------------------------------------------------------------------------
CREATE PROCEDURE sp_CreateEventBooking(
    IN p_client_id INT,
    IN p_venue_id INT,
    IN p_event_name VARCHAR(150),
    IN p_event_type ENUM('Wedding', 'Corporate', 'Birthday', 'Conference', 'Concert', 'Party', 'Other'),
    IN p_description TEXT,
    IN p_event_date DATE,
    IN p_start_time TIME,
    IN p_end_time TIME,
    IN p_expected_guests INT,
    IN p_budget DECIMAL(15, 2),
    IN p_special_requests TEXT,
    OUT p_event_id INT,
    OUT p_booking_id INT,
    OUT p_success BOOLEAN,
    OUT p_message VARCHAR(255)
)
BEGIN
    DECLARE v_venue_price DECIMAL(12, 2);
    DECLARE v_venue_available BOOLEAN DEFAULT TRUE;
    DECLARE v_client_exists INT DEFAULT 0;
    
    -- Start transaction
    START TRANSACTION;
    
    -- Validation: Check if client exists
    SELECT COUNT(*) INTO v_client_exists FROM User WHERE user_id = p_client_id AND role = 'Client' AND deleted_at IS NULL;
    IF v_client_exists = 0 THEN
        SET p_success = FALSE;
        SET p_message = 'Error: Client not found or invalid';
        ROLLBACK;
    ELSE
        -- Validation: Check venue availability
        SELECT COUNT(*) INTO v_venue_available FROM Booking 
        WHERE venue_id = p_venue_id 
        AND event_date = p_event_date 
        AND booking_status NOT IN ('Cancelled');
        
        IF v_venue_available > 0 THEN
            SET p_success = FALSE;
            SET p_message = 'Error: Venue is not available on the selected date';
            ROLLBACK;
        ELSE
            -- Get venue price
            SELECT price_per_day INTO v_venue_price FROM Venue WHERE venue_id = p_venue_id;
            
            IF v_venue_price IS NULL THEN
                SET p_success = FALSE;
                SET p_message = 'Error: Venue not found';
                ROLLBACK;
            ELSE
                -- Create Event
                INSERT INTO Event (client_id, venue_id, event_name, event_type, description, 
                                   event_date, start_time, end_time, expected_guests, budget, 
                                   special_requests, status)
                VALUES (p_client_id, p_venue_id, p_event_name, p_event_type, p_description,
                        p_event_date, p_start_time, p_end_time, p_expected_guests, p_budget,
                        p_special_requests, 'Planning');
                
                SET p_event_id = LAST_INSERT_ID();
                
                -- Create Booking
                INSERT INTO Booking (event_id, venue_id, event_date, venue_cost, services_cost,
                                     total_amount, discount_amount, final_amount, booking_status)
                VALUES (p_event_id, p_venue_id, p_event_date, v_venue_price, 0,
                        v_venue_price, 0, v_venue_price, 'Pending');
                
                SET p_booking_id = LAST_INSERT_ID();
                
                -- Mark venue as unavailable
                INSERT INTO Venue_Availability (venue_id, availability_date, is_available, reason)
                VALUES (p_venue_id, p_event_date, FALSE, 'Booked for event')
                ON DUPLICATE KEY UPDATE is_available = FALSE, reason = 'Booked for event';
                
                SET p_success = TRUE;
                SET p_message = 'Booking created successfully';
                COMMIT;
            END IF;
        END IF;
    END IF;
END //

-- -----------------------------------------------------------------------------
-- 4.2 SP: Calculate Total Event Cost
-- Calculates complete cost including venue, services, and staff
-- -----------------------------------------------------------------------------
CREATE PROCEDURE sp_CalculateEventCost(
    IN p_event_id INT,
    OUT p_venue_cost DECIMAL(12, 2),
    OUT p_services_cost DECIMAL(12, 2),
    OUT p_staff_cost DECIMAL(12, 2),
    OUT p_total_cost DECIMAL(12, 2),
    OUT p_success BOOLEAN,
    OUT p_message VARCHAR(255)
)
BEGIN
    DECLARE v_event_exists INT DEFAULT 0;
    
    -- Check if event exists
    SELECT COUNT(*) INTO v_event_exists FROM Event WHERE event_id = p_event_id;
    
    IF v_event_exists = 0 THEN
        SET p_success = FALSE;
        SET p_message = 'Error: Event not found';
        SET p_venue_cost = 0;
        SET p_services_cost = 0;
        SET p_staff_cost = 0;
        SET p_total_cost = 0;
    ELSE
        -- Calculate venue cost from booking
        SELECT venue_cost INTO p_venue_cost 
        FROM Booking WHERE event_id = p_event_id;
        
        -- Calculate services cost
        SELECT COALESCE(SUM(total_price), 0) INTO p_services_cost
        FROM Event_Service 
        WHERE event_id = p_event_id AND status != 'Cancelled';
        
        -- Calculate staff cost
        SELECT COALESCE(SUM(total_cost), 0) INTO p_staff_cost
        FROM Event_Staff 
        WHERE event_id = p_event_id AND status != 'Cancelled';
        
        -- Calculate total
        SET p_total_cost = COALESCE(p_venue_cost, 0) + COALESCE(p_services_cost, 0) + COALESCE(p_staff_cost, 0);
        
        -- Update event total cost
        UPDATE Event SET total_cost = p_total_cost WHERE event_id = p_event_id;
        
        -- Update booking totals
        UPDATE Booking 
        SET services_cost = p_services_cost,
            total_amount = COALESCE(p_venue_cost, 0) + p_services_cost + p_staff_cost,
            final_amount = COALESCE(p_venue_cost, 0) + p_services_cost + p_staff_cost - discount_amount
        WHERE event_id = p_event_id;
        
        SET p_success = TRUE;
        SET p_message = 'Cost calculated and updated successfully';
    END IF;
END //

-- -----------------------------------------------------------------------------
-- 4.3 SP: Assign Vendor Service to Event
-- Adds a service to an event and recalculates costs
-- -----------------------------------------------------------------------------
CREATE PROCEDURE sp_AssignServiceToEvent(
    IN p_event_id INT,
    IN p_service_id INT,
    IN p_quantity INT,
    IN p_special_instructions TEXT,
    IN p_assigned_by INT,
    OUT p_event_service_id INT,
    OUT p_success BOOLEAN,
    OUT p_message VARCHAR(255)
)
BEGIN
    DECLARE v_unit_price DECIMAL(12, 2);
    DECLARE v_vendor_id INT;
    DECLARE v_event_exists INT DEFAULT 0;
    DECLARE v_service_exists INT DEFAULT 0;
    DECLARE v_total_price DECIMAL(12, 2);
    
    -- Validation
    SELECT COUNT(*) INTO v_event_exists FROM Event WHERE event_id = p_event_id;
    SELECT COUNT(*) INTO v_service_exists FROM Service WHERE service_id = p_service_id AND is_active = TRUE;
    
    IF v_event_exists = 0 THEN
        SET p_success = FALSE;
        SET p_message = 'Error: Event not found';
    ELSEIF v_service_exists = 0 THEN
        SET p_success = FALSE;
        SET p_message = 'Error: Service not found or inactive';
    ELSEIF p_quantity <= 0 THEN
        SET p_success = FALSE;
        SET p_message = 'Error: Quantity must be greater than 0';
    ELSE
        -- Get service price and vendor
        SELECT base_price, vendor_id INTO v_unit_price, v_vendor_id
        FROM Service WHERE service_id = p_service_id;
        
        SET v_total_price = v_unit_price * p_quantity;
        
        START TRANSACTION;
        
        -- Insert event service
        INSERT INTO Event_Service (event_id, service_id, quantity, unit_price, total_price, 
                                   special_instructions, status)
        VALUES (p_event_id, p_service_id, p_quantity, v_unit_price, v_total_price,
                p_special_instructions, 'Confirmed');
        
        SET p_event_service_id = LAST_INSERT_ID();
        
        -- Recalculate costs
        CALL sp_CalculateEventCost(p_event_id, 
                                   @venue_cost, @services_cost, @staff_cost, @total_cost, 
                                   @calc_success, @calc_message);
        
        -- Log audit
        INSERT INTO Audit_Log (table_name, record_id, action, new_values, performed_by)
        VALUES ('Event_Service', p_event_service_id, 'INSERT', 
                JSON_OBJECT('event_id', p_event_id, 'service_id', p_service_id, 'quantity', p_quantity),
                p_assigned_by);
        
        COMMIT;
        
        SET p_success = TRUE;
        SET p_message = 'Service assigned successfully';
    END IF;
END //

-- -----------------------------------------------------------------------------
-- 4.4 SP: Get Monthly Revenue Report
-- Generates revenue analytics for a date range
-- -----------------------------------------------------------------------------
CREATE PROCEDURE sp_GetMonthlyRevenueReport(
    IN p_start_date DATE,
    IN p_end_date DATE
)
BEGIN
    SELECT 
        DATE_FORMAT(p.payment_date, '%Y-%m') AS month,
        COUNT(DISTINCT p.booking_id) AS total_bookings,
        COUNT(p.payment_id) AS total_payments,
        SUM(CASE WHEN p.payment_type = 'Deposit' THEN p.amount ELSE 0 END) AS deposit_revenue,
        SUM(CASE WHEN p.payment_type = 'Installment' THEN p.amount ELSE 0 END) AS installment_revenue,
        SUM(CASE WHEN p.payment_type = 'Full Payment' THEN p.amount ELSE 0 END) AS full_payment_revenue,
        SUM(CASE WHEN p.payment_type = 'Refund' THEN -p.amount ELSE 0 END) AS refund_amount,
        SUM(CASE WHEN p.payment_type != 'Refund' THEN p.amount ELSE 0 END) AS gross_revenue,
        SUM(p.amount) AS net_revenue,
        AVG(p.amount) AS avg_payment_amount
    FROM Payment p
    WHERE p.payment_date BETWEEN p_start_date AND p_end_date
      AND p.status = 'Completed'
    GROUP BY DATE_FORMAT(p.payment_date, '%Y-%m')
    ORDER BY month;
END //

-- -----------------------------------------------------------------------------
-- 4.5 SP: Cancel Booking
-- Cancels a booking with proper validation and audit logging
-- -----------------------------------------------------------------------------
CREATE PROCEDURE sp_CancelBooking(
    IN p_booking_id INT,
    IN p_cancelled_by INT,
    IN p_reason TEXT,
    OUT p_success BOOLEAN,
    OUT p_message VARCHAR(255)
)
BEGIN
    DECLARE v_event_id INT;
    DECLARE v_venue_id INT;
    DECLARE v_event_date DATE;
    DECLARE v_current_status VARCHAR(20);
    DECLARE v_booking_exists INT DEFAULT 0;
    
    -- Check if booking exists
    SELECT COUNT(*) INTO v_booking_exists FROM Booking WHERE booking_id = p_booking_id;
    
    IF v_booking_exists = 0 THEN
        SET p_success = FALSE;
        SET p_message = 'Error: Booking not found';
    ELSE
        -- Get booking details
        SELECT event_id, venue_id, event_date, booking_status 
        INTO v_event_id, v_venue_id, v_event_date, v_current_status
        FROM Booking WHERE booking_id = p_booking_id;
        
        -- Validation: Cannot cancel already cancelled or completed bookings
        IF v_current_status = 'Cancelled' THEN
            SET p_success = FALSE;
            SET p_message = 'Error: Booking is already cancelled';
        ELSEIF v_current_status = 'Completed' THEN
            SET p_success = FALSE;
            SET p_message = 'Error: Cannot cancel a completed booking';
        ELSE
            START TRANSACTION;
            
            -- Update booking status
            UPDATE Booking 
            SET booking_status = 'Cancelled',
                cancelled_by = p_cancelled_by,
                cancelled_at = NOW(),
                cancellation_reason = p_reason,
                updated_at = NOW()
            WHERE booking_id = p_booking_id;
            
            -- Update event status
            UPDATE Event 
            SET status = 'Cancelled', updated_at = NOW()
            WHERE event_id = v_event_id;
            
            -- Update related event services
            UPDATE Event_Service 
            SET status = 'Cancelled', updated_at = NOW()
            WHERE event_id = v_event_id;
            
            -- Update related event staff
            UPDATE Event_Staff 
            SET status = 'Cancelled'
            WHERE event_id = v_event_id;
            
            -- Free up venue availability
            UPDATE Venue_Availability 
            SET is_available = TRUE, reason = 'Booking cancelled'
            WHERE venue_id = v_venue_id AND availability_date = v_event_date;
            
            -- Log audit
            INSERT INTO Audit_Log (table_name, record_id, action, old_values, new_values, performed_by)
            VALUES ('Booking', p_booking_id, 'CANCEL', 
                    JSON_OBJECT('status', v_current_status),
                    JSON_OBJECT('status', 'Cancelled', 'reason', p_reason),
                    p_cancelled_by);
            
            COMMIT;
            
            SET p_success = TRUE;
            SET p_message = 'Booking cancelled successfully';
        END IF;
    END IF;
END //

-- -----------------------------------------------------------------------------
-- 4.6 SP: Process Payment
-- Records a payment and updates booking payment status
-- -----------------------------------------------------------------------------
CREATE PROCEDURE sp_ProcessPayment(
    IN p_booking_id INT,
    IN p_amount DECIMAL(12, 2),
    IN p_payment_method ENUM('Credit Card', 'Debit Card', 'Bank Transfer', 'Cash', 'Check', 'Online'),
    IN p_payment_type ENUM('Deposit', 'Installment', 'Full Payment', 'Refund'),
    IN p_transaction_id VARCHAR(100),
    IN p_processed_by INT,
    IN p_notes TEXT,
    OUT p_payment_id INT,
    OUT p_success BOOLEAN,
    OUT p_message VARCHAR(255)
)
BEGIN
    DECLARE v_final_amount DECIMAL(12, 2);
    DECLARE v_paid_amount DECIMAL(12, 2);
    DECLARE v_booking_exists INT DEFAULT 0;
    DECLARE v_booking_status VARCHAR(20);
    
    -- Check booking
    SELECT COUNT(*), booking_status, final_amount 
    INTO v_booking_exists, v_booking_status, v_final_amount
    FROM Booking WHERE booking_id = p_booking_id;
    
    IF v_booking_exists = 0 THEN
        SET p_success = FALSE;
        SET p_message = 'Error: Booking not found';
    ELSEIF v_booking_status = 'Cancelled' THEN
        SET p_success = FALSE;
        SET p_message = 'Error: Cannot process payment for cancelled booking';
    ELSEIF p_amount <= 0 THEN
        SET p_success = FALSE;
        SET p_message = 'Error: Payment amount must be positive';
    ELSE
        START TRANSACTION;
        
        -- Insert payment record
        INSERT INTO Payment (booking_id, amount, payment_method, payment_type, 
                            transaction_id, status, processed_by, notes)
        VALUES (p_booking_id, p_amount, p_payment_method, p_payment_type,
                p_transaction_id, 'Completed', p_processed_by, p_notes);
        
        SET p_payment_id = LAST_INSERT_ID();
        
        -- Calculate total paid amount
        SELECT COALESCE(SUM(amount), 0) INTO v_paid_amount
        FROM Payment 
        WHERE booking_id = p_booking_id AND status = 'Completed' AND payment_type != 'Refund';
        
        -- Update booking payment status
        UPDATE Booking 
        SET payment_status = CASE 
                WHEN v_paid_amount >= v_final_amount THEN 'Paid'
                WHEN v_paid_amount > 0 THEN 'Partial'
                ELSE 'Unpaid'
            END,
            booking_status = CASE 
                WHEN booking_status = 'Pending' AND v_paid_amount > 0 THEN 'Confirmed'
                ELSE booking_status
            END,
            confirmed_by = CASE 
                WHEN booking_status = 'Pending' AND v_paid_amount > 0 THEN p_processed_by
                ELSE confirmed_by
            END,
            confirmed_at = CASE 
                WHEN booking_status = 'Pending' AND v_paid_amount > 0 THEN NOW()
                ELSE confirmed_at
            END,
            updated_at = NOW()
        WHERE booking_id = p_booking_id;
        
        COMMIT;
        
        SET p_success = TRUE;
        SET p_message = 'Payment processed successfully';
    END IF;
END //

-- -----------------------------------------------------------------------------
-- 4.7 SP: Assign Staff to Event
-- Assigns staff members to an event
-- -----------------------------------------------------------------------------
CREATE PROCEDURE sp_AssignStaffToEvent(
    IN p_event_id INT,
    IN p_staff_id INT,
    IN p_role_assigned VARCHAR(50),
    IN p_assigned_hours DECIMAL(5, 2),
    IN p_assigned_by INT,
    OUT p_event_staff_id INT,
    OUT p_success BOOLEAN,
    OUT p_message VARCHAR(255)
)
BEGIN
    DECLARE v_staff_rate DECIMAL(8, 2);
    DECLARE v_staff_active BOOLEAN;
    DECLARE v_event_exists INT DEFAULT 0;
    DECLARE v_staff_exists INT DEFAULT 0;
    DECLARE v_already_assigned INT DEFAULT 0;
    
    -- Validation
    SELECT COUNT(*) INTO v_event_exists FROM Event WHERE event_id = p_event_id;
    SELECT COUNT(*), hourly_rate, is_active 
    INTO v_staff_exists, v_staff_rate, v_staff_active
    FROM Staff WHERE staff_id = p_staff_id;
    
    SELECT COUNT(*) INTO v_already_assigned 
    FROM Event_Staff WHERE event_id = p_event_id AND staff_id = p_staff_id;
    
    IF v_event_exists = 0 THEN
        SET p_success = FALSE;
        SET p_message = 'Error: Event not found';
    ELSEIF v_staff_exists = 0 THEN
        SET p_success = FALSE;
        SET p_message = 'Error: Staff not found';
    ELSEIF v_staff_active = FALSE THEN
        SET p_success = FALSE;
        SET p_message = 'Error: Staff is not active';
    ELSEIF v_already_assigned > 0 THEN
        SET p_success = FALSE;
        SET p_message = 'Error: Staff already assigned to this event';
    ELSEIF p_assigned_hours <= 0 THEN
        SET p_success = FALSE;
        SET p_message = 'Error: Assigned hours must be positive';
    ELSE
        START TRANSACTION;
        
        INSERT INTO Event_Staff (event_id, staff_id, role_assigned, assigned_hours, hourly_rate, status)
        VALUES (p_event_id, p_staff_id, p_role_assigned, p_assigned_hours, v_staff_rate, 'Assigned');
        
        SET p_event_staff_id = LAST_INSERT_ID();
        
        -- Recalculate event costs
        CALL sp_CalculateEventCost(p_event_id, 
                                   @v_cost, @s_cost, @st_cost, @t_cost, 
                                   @calc_success, @calc_message);
        
        -- Log audit
        INSERT INTO Audit_Log (table_name, record_id, action, new_values, performed_by)
        VALUES ('Event_Staff', p_event_staff_id, 'INSERT',
                JSON_OBJECT('event_id', p_event_id, 'staff_id', p_staff_id, 'role', p_role_assigned),
                p_assigned_by);
        
        COMMIT;
        
        SET p_success = TRUE;
        SET p_message = 'Staff assigned successfully';
    END IF;
END //

DELIMITER ;

-- =============================================================================
-- SECTION 5: TRIGGERS
-- =============================================================================

DELIMITER //

-- -----------------------------------------------------------------------------
-- 5.1 TRIGGER: Prevent Double Booking
-- Before insert on Booking, check if venue is already booked
-- -----------------------------------------------------------------------------
CREATE TRIGGER trg_PreventDoubleBooking
BEFORE INSERT ON Booking
FOR EACH ROW
BEGIN
    DECLARE v_existing_booking INT DEFAULT 0;
    
    SELECT COUNT(*) INTO v_existing_booking
    FROM Booking
    WHERE venue_id = NEW.venue_id 
      AND event_date = NEW.event_date
      AND booking_status NOT IN ('Cancelled');
    
    IF v_existing_booking > 0 THEN
        SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT = 'Error: Venue is already booked for the selected date';
    END IF;
END //

-- -----------------------------------------------------------------------------
-- 5.2 TRIGGER: Auto-update Payment After Service Addition
-- After insert on Event_Service, update booking totals
-- -----------------------------------------------------------------------------
CREATE TRIGGER trg_UpdatePaymentAfterService
AFTER INSERT ON Event_Service
FOR EACH ROW
BEGIN
    DECLARE v_event_id INT;
    DECLARE v_booking_id INT;
    DECLARE v_services_total DECIMAL(12, 2);
    DECLARE v_venue_cost DECIMAL(12, 2);
    
    SET v_event_id = NEW.event_id;
    
    -- Get booking ID
    SELECT booking_id, venue_cost INTO v_booking_id, v_venue_cost
    FROM Booking WHERE event_id = v_event_id;
    
    IF v_booking_id IS NOT NULL THEN
        -- Calculate total services cost
        SELECT COALESCE(SUM(total_price), 0) INTO v_services_total
        FROM Event_Service
        WHERE event_id = v_event_id AND status != 'Cancelled';
        
        -- Update booking
        UPDATE Booking 
        SET services_cost = v_services_total,
            total_amount = v_venue_cost + v_services_total,
            final_amount = v_venue_cost + v_services_total - discount_amount,
            updated_at = NOW()
        WHERE booking_id = v_booking_id;
    END IF;
END //

-- -----------------------------------------------------------------------------
-- 5.3 TRIGGER: Log Booking Cancellation
-- After update on Booking when status changes to Cancelled
-- -----------------------------------------------------------------------------
CREATE TRIGGER trg_LogBookingCancellation
AFTER UPDATE ON Booking
FOR EACH ROW
BEGIN
    IF OLD.booking_status != 'Cancelled' AND NEW.booking_status = 'Cancelled' THEN
        INSERT INTO Audit_Log (table_name, record_id, action, old_values, new_values, performed_by)
        VALUES ('Booking', NEW.booking_id, 'CANCEL',
                JSON_OBJECT('status', OLD.booking_status, 'final_amount', OLD.final_amount),
                JSON_OBJECT('status', NEW.booking_status, 'reason', NEW.cancellation_reason),
                NEW.cancelled_by);
    END IF;
END //

-- -----------------------------------------------------------------------------
-- 5.4 TRIGGER: Update Vendor Rating After Review
-- After insert on Review, recalculate vendor average rating
-- -----------------------------------------------------------------------------
CREATE TRIGGER trg_UpdateVendorRating
AFTER INSERT ON Review
FOR EACH ROW
BEGIN
    DECLARE v_new_rating DECIMAL(2, 1);
    
    IF NEW.vendor_id IS NOT NULL THEN
        SELECT AVG(overall_rating) INTO v_new_rating
        FROM Review
        WHERE vendor_id = NEW.vendor_id;
        
        UPDATE Vendor 
        SET rating = v_new_rating,
            updated_at = NOW()
        WHERE vendor_id = NEW.vendor_id;
    END IF;
END //

-- -----------------------------------------------------------------------------
-- 5.5 TRIGGER: Audit Log for Payment Updates
-- After insert on Payment, log the transaction
-- -----------------------------------------------------------------------------
CREATE TRIGGER trg_AuditPaymentInsert
AFTER INSERT ON Payment
FOR EACH ROW
BEGIN
    INSERT INTO Audit_Log (table_name, record_id, action, new_values, performed_by)
    VALUES ('Payment', NEW.payment_id, 'INSERT',
            JSON_OBJECT('booking_id', NEW.booking_id, 'amount', NEW.amount, 
                       'method', NEW.payment_method, 'type', NEW.payment_type),
            NEW.processed_by);
END //

DELIMITER ;

-- =============================================================================
-- SECTION 6: SAMPLE DATA INSERTION
-- =============================================================================

-- -----------------------------------------------------------------------------
-- 6.1 USERS (10 users: 2 Admins, 6 Clients, 2 Staff)
-- -----------------------------------------------------------------------------
INSERT INTO User (first_name, last_name, email, password_hash, phone, address, city, country, role, status) VALUES
('John', 'Smith', 'john.smith@eventplanner.com', '$2y$10$hashhashhash', '+1-555-0101', '123 Admin St', 'New York', 'USA', 'Admin', 'Active'),
('Sarah', 'Johnson', 'sarah.j@eventplanner.com', '$2y$10$hashhashhash', '+1-555-0102', '456 Admin Ave', 'Los Angeles', 'USA', 'Admin', 'Active'),
('Michael', 'Brown', 'michael.brown@email.com', '$2y$10$hashhashhash', '+1-555-0103', '789 Oak Street', 'Chicago', 'USA', 'Client', 'Active'),
('Emily', 'Davis', 'emily.davis@email.com', '$2y$10$hashhashhash', '+1-555-0104', '321 Pine Road', 'Houston', 'USA', 'Client', 'Active'),
('David', 'Wilson', 'david.wilson@email.com', '$2y$10$hashhashhash', '+1-555-0105', '654 Maple Ave', 'Phoenix', 'USA', 'Client', 'Active'),
('Jessica', 'Martinez', 'jessica.m@email.com', '$2y$10$hashhashhash', '+1-555-0106', '987 Cedar Lane', 'Philadelphia', 'USA', 'Client', 'Active'),
('Robert', 'Anderson', 'robert.a@email.com', '$2y$10$hashhashhash', '+1-555-0107', '147 Birch Blvd', 'San Antonio', 'USA', 'Client', 'Active'),
('Jennifer', 'Taylor', 'jennifer.t@email.com', '$2y$10$hashhashhash', '+1-555-0108', '258 Spruce Way', 'San Diego', 'USA', 'Client', 'Active'),
('James', 'Thomas', 'james.thomas@eventplanner.com', '$2y$10$hashhashhash', '+1-555-0109', '369 Willow Dr', 'Dallas', 'USA', 'Staff', 'Active'),
('Lisa', 'Garcia', 'lisa.garcia@eventplanner.com', '$2y$10$hashhashhash', '+1-555-0110', '753 Elm Court', 'San Jose', 'USA', 'Staff', 'Active');

-- -----------------------------------------------------------------------------
-- 6.2 VENUES (5 venues)
-- -----------------------------------------------------------------------------
INSERT INTO Venue (venue_name, description, address, city, state, capacity, price_per_day, amenities, contact_person, contact_phone, contact_email, status) VALUES
('Grand Ballroom Plaza', 'Luxurious ballroom with crystal chandeliers and marble floors', '1000 Grand Ave', 'New York', 'NY', 500, 5000.00, '["WiFi", "Parking", "Catering Kitchen", "Stage", "AV Equipment"]', 'Robert Chen', '+1-555-0201', 'bookings@grandballroom.com', 'Available'),
('Seaside Garden Resort', 'Beautiful oceanfront venue with garden ceremony space', '200 Ocean Drive', 'Miami', 'FL', 300, 3500.00, '["Beach Access", "Pool", "Spa", "Parking", "Outdoor Seating"]', 'Maria Santos', '+1-555-0202', 'events@seasidegarden.com', 'Available'),
('Mountain View Lodge', 'Rustic lodge with stunning mountain views', '300 Mountain Rd', 'Denver', 'CO', 200, 2500.00, '["Fireplace", "Hiking Trails", "Parking", "Catering Kitchen"]', 'Tom Wilson', '+1-555-0203', 'reservations@mountainview.com', 'Available'),
('Urban Loft Events', 'Modern industrial loft in downtown', '400 Industrial St', 'Chicago', 'IL', 150, 2000.00, '["WiFi", "Sound System", "Bar Area", "Rooftop Access"]', 'Amy Lee', '+1-555-0204', 'info@urbanloft.com', 'Available'),
('Royal Garden Hotel', 'Elegant hotel ballroom with garden terrace', '500 Royal Blvd', 'Los Angeles', 'CA', 400, 4500.00, '["Valet Parking", "Spa", "Pool", "Business Center", "Concierge"]', 'Kevin Park', '+1-555-0205', 'events@royalgarden.com', 'Available');

-- -----------------------------------------------------------------------------
-- 6.3 VENDORS (8 vendors)
-- -----------------------------------------------------------------------------
INSERT INTO Vendor (vendor_name, business_type, description, contact_person, email, phone, address, city, rating, pricing_tier, status) VALUES
('Gourmet Delights Catering', 'Catering', 'Premium catering services for all events', 'Chef Antonio', 'info@gourmetdelights.com', '+1-555-0301', '100 Food St', 'New York', 4.8, 'Premium', 'Active'),
('Capture Moments Photography', 'Photography', 'Professional wedding and event photography', 'Lisa Wong', 'book@capturemoments.com', '+1-555-0302', '200 Photo Ave', 'Los Angeles', 4.9, 'Premium', 'Active'),
('Elegant Events Decor', 'Decoration', 'Full-service event decoration and design', 'Sarah Miller', 'design@elegantevents.com', '+1-555-0303', '300 Design Rd', 'Chicago', 4.5, 'Standard', 'Active'),
('Sound Wave DJs', 'Music', 'Professional DJ services for all occasions', 'DJ Mike', 'bookings@soundwavedjs.com', '+1-555-0304', '400 Music Blvd', 'Miami', 4.7, 'Standard', 'Active'),
('Luxury Rides Transportation', 'Transportation', 'Premium limousine and transportation services', 'James Cooper', 'reserve@luxuryrides.com', '+1-555-0305', '500 Transport Way', 'Houston', 4.6, 'Luxury', 'Active'),
('Secure Events Security', 'Security', 'Professional event security services', 'Officer Davis', 'contact@secureevents.com', '+1-555-0306', '600 Security St', 'Phoenix', 4.4, 'Standard', 'Active'),
('Floral Fantasy Designs', 'Decoration', 'Beautiful floral arrangements for events', 'Rose Petal', 'orders@floralfantasy.com', '+1-555-0307', '700 Flower Lane', 'San Diego', 4.8, 'Premium', 'Active'),
('Party Time Rentals', 'Other', 'Event equipment and furniture rentals', 'Mark Johnson', 'rentals@partytime.com', '+1-555-0308', '800 Rental Rd', 'Dallas', 4.3, 'Budget', 'Active');

-- -----------------------------------------------------------------------------
-- 6.4 SERVICES (Multiple services per vendor)
-- -----------------------------------------------------------------------------
INSERT INTO Service (vendor_id, service_name, description, base_price, price_type, min_quantity, max_quantity, is_active) VALUES
-- Gourmet Delights Catering (vendor_id: 1)
(1, 'Premium Buffet', 'Full-service premium buffet with 20+ items', 75.00, 'Per Person', 50, 500, TRUE),
(1, 'Plated Dinner Service', 'Elegant plated dinner with 3 courses', 95.00, 'Per Person', 30, 300, TRUE),
(1, 'Cocktail Reception', 'Appetizers and drinks service', 45.00, 'Per Person', 20, NULL, TRUE),
-- Capture Moments Photography (vendor_id: 2)
(2, 'Full Day Photography', 'Complete event coverage with 2 photographers', 2500.00, 'Fixed', 1, 1, TRUE),
(2, 'Photo Booth Rental', 'Fun photo booth with props and prints', 500.00, 'Fixed', 1, 3, TRUE),
-- Elegant Events Decor (vendor_id: 3)
(3, 'Basic Decoration Package', 'Table centerpieces and basic decor', 800.00, 'Fixed', 1, 1, TRUE),
(3, 'Premium Decoration Package', 'Full venue transformation with lighting', 3500.00, 'Fixed', 1, 1, TRUE),
-- Sound Wave DJs (vendor_id: 4)
(4, 'DJ Service - 4 Hours', 'Professional DJ with sound system', 600.00, 'Fixed', 1, 1, TRUE),
(4, 'DJ Service - 8 Hours', 'Full day DJ service with lighting', 1000.00, 'Fixed', 1, 1, TRUE),
-- Luxury Rides Transportation (vendor_id: 5)
(5, 'Stretch Limousine', 'Luxury limo for 8 passengers', 150.00, 'Per Hour', 3, 8, TRUE),
(5, 'Party Bus', 'Large party bus for 20+ guests', 300.00, 'Per Hour', 4, 10, TRUE),
-- Secure Events Security (vendor_id: 6)
(6, 'Security Guard', 'Professional security personnel', 50.00, 'Per Hour', 4, 12, TRUE),
-- Floral Fantasy Designs (vendor_id: 7)
(7, 'Bridal Bouquet', 'Beautiful bridal bouquet', 150.00, 'Fixed', 1, 1, TRUE),
(7, 'Centerpiece Arrangement', 'Elegant table centerpieces', 75.00, 'Fixed', 5, 50, TRUE),
-- Party Time Rentals (vendor_id: 8)
(8, 'Chair Rental', 'Elegant event chairs', 5.00, 'Per Person', 20, 500, TRUE),
(8, 'Table Rental', 'Round and rectangular tables', 15.00, 'Fixed', 5, 50, TRUE);

-- -----------------------------------------------------------------------------
-- 6.5 EVENTS (10 events)
-- -----------------------------------------------------------------------------
INSERT INTO Event (client_id, venue_id, event_name, event_type, description, event_date, start_time, end_time, expected_guests, budget, status, special_requests) VALUES
(3, 1, 'Johnson Wedding Reception', 'Wedding', 'Elegant wedding reception for 200 guests', '2024-06-15', '17:00:00', '23:00:00', 200, 50000.00, 'Confirmed', 'Vegetarian options required'),
(4, 2, 'TechCorp Annual Gala', 'Corporate', 'Annual corporate celebration dinner', '2024-07-20', '18:00:00', '22:00:00', 250, 75000.00, 'Confirmed', 'AV equipment needed for presentations'),
(5, 3, 'Brown Family Reunion', 'Party', 'Large family gathering with outdoor activities', '2024-08-10', '12:00:00', '20:00:00', 150, 20000.00, 'Planning', 'BBQ setup and outdoor games'),
(6, 4, 'Martinez Birthday Bash', 'Birthday', '50th birthday celebration', '2024-09-05', '19:00:00', '02:00:00', 100, 15000.00, 'Confirmed', 'DJ and dance floor priority'),
(7, 5, 'Anderson Product Launch', 'Corporate', 'New product launch event', '2024-10-12', '10:00:00', '16:00:00', 300, 100000.00, 'Planning', 'Stage setup and media area'),
(8, 1, 'Taylor Anniversary Dinner', 'Wedding', '25th wedding anniversary celebration', '2024-11-20', '18:00:00', '22:00:00', 80, 25000.00, 'Confirmed', 'Intimate setting with live music'),
(3, 2, 'Smith Retirement Party', 'Party', 'Retirement celebration for company executive', '2024-12-15', '17:00:00', '21:00:00', 180, 35000.00, 'Planning', 'Photo slideshow setup'),
(4, 3, 'Davis Conference 2024', 'Conference', 'Annual industry conference', '2025-01-20', '08:00:00', '18:00:00', 400, 120000.00, 'Planning', 'Multiple breakout rooms needed'),
(5, 4, 'Wilson New Year Eve Party', 'Party', 'New Year celebration party', '2024-12-31', '20:00:00', '03:00:00', 120, 30000.00, 'Confirmed', 'Countdown celebration setup'),
(6, 5, 'Martinez Baby Shower', 'Party', 'Baby shower celebration', '2024-05-25', '14:00:00', '18:00:00', 60, 8000.00, 'Completed', 'Gender reveal moment');

-- -----------------------------------------------------------------------------
-- 6.6 EVENT_SERVICES (Linking services to events)
-- -----------------------------------------------------------------------------
INSERT INTO Event_Service (event_id, service_id, quantity, unit_price, total_price, special_instructions, status) VALUES
-- Johnson Wedding (event_id: 1)
(1, 1, 200, 75.00, 15000.00, 'Include vegetarian options', 'Confirmed'),
(1, 4, 1, 2500.00, 2500.00, 'Full day coverage', 'Confirmed'),
(1, 7, 1, 3500.00, 3500.00, 'White and gold theme', 'Confirmed'),
(1, 9, 1, 1000.00, 1000.00, 'Wedding playlist', 'Confirmed'),
-- TechCorp Gala (event_id: 2)
(2, 2, 250, 95.00, 23750.00, 'Corporate menu', 'Confirmed'),
(2, 4, 1, 2500.00, 2500.00, 'Event coverage', 'Confirmed'),
(2, 8, 1, 600.00, 600.00, 'Background music', 'Confirmed'),
-- Brown Family Reunion (event_id: 3)
(3, 3, 150, 45.00, 6750.00, 'BBQ style appetizers', 'Confirmed'),
(3, 15, 150, 5.00, 750.00, 'Outdoor chairs', 'Confirmed'),
-- Martinez Birthday (event_id: 4)
(4, 1, 100, 75.00, 7500.00, 'Party menu', 'Confirmed'),
(4, 9, 1, 1000.00, 1000.00, 'Dance music', 'Confirmed'),
(4, 5, 1, 500.00, 500.00, 'Photo booth with props', 'Confirmed'),
-- Anderson Product Launch (event_id: 5)
(5, 2, 300, 95.00, 28500.00, 'Premium service', 'Pending'),
(5, 4, 1, 2500.00, 2500.00, 'Product shots', 'Pending'),
-- Taylor Anniversary (event_id: 6)
(6, 2, 80, 95.00, 7600.00, 'Anniversary dinner', 'Confirmed'),
(6, 13, 1, 150.00, 150.00, 'Bridal style bouquet', 'Confirmed'),
-- Smith Retirement (event_id: 7)
(7, 1, 180, 75.00, 13500.00, 'Buffet style', 'Pending'),
(7, 4, 1, 2500.00, 2500.00, 'Memory book photos', 'Pending'),
-- Davis Conference (event_id: 8)
(8, 3, 400, 45.00, 18000.00, 'Coffee break service', 'Pending'),
(8, 11, 2, 300.00, 600.00, 'Shuttle service', 'Pending'),
-- Wilson NYE Party (event_id: 9)
(9, 1, 120, 75.00, 9000.00, 'Party menu', 'Confirmed'),
(9, 9, 1, 1000.00, 1000.00, 'Countdown music', 'Confirmed'),
(9, 5, 1, 500.00, 500.00, 'Party photos', 'Confirmed'),
-- Martinez Baby Shower (event_id: 10) - Completed
(10, 3, 60, 45.00, 2700.00, 'Light refreshments', 'Delivered'),
(10, 14, 8, 75.00, 600.00, 'Pink and blue flowers', 'Delivered');

-- -----------------------------------------------------------------------------
-- 6.7 BOOKINGS (15 bookings)
-- -----------------------------------------------------------------------------
INSERT INTO Booking (event_id, venue_id, event_date, venue_cost, services_cost, total_amount, discount_amount, final_amount, booking_status, payment_status, confirmed_by, confirmed_at, notes) VALUES
(1, 1, '2024-06-15', 5000.00, 22000.00, 27000.00, 1000.00, 26000.00, 'Confirmed', 'Paid', 1, '2024-03-15 10:30:00', 'Wedding package deal'),
(2, 2, '2024-07-20', 3500.00, 26850.00, 30350.00, 0.00, 30350.00, 'Confirmed', 'Partial', 1, '2024-04-01 14:00:00', 'Corporate account'),
(3, 3, '2024-08-10', 2500.00, 7500.00, 10000.00, 500.00, 9500.00, 'Confirmed', 'Paid', 2, '2024-05-01 09:00:00', 'Family discount applied'),
(4, 4, '2024-09-05', 2000.00, 9000.00, 11000.00, 0.00, 11000.00, 'Confirmed', 'Paid', 1, '2024-06-10 11:00:00', 'Birthday special'),
(5, 5, '2024-10-12', 4500.00, 31000.00, 35500.00, 2000.00, 33500.00, 'Pending', 'Unpaid', NULL, NULL, 'Awaiting deposit'),
(6, 1, '2024-11-20', 5000.00, 7750.00, 12750.00, 750.00, 12000.00, 'Confirmed', 'Partial', 2, '2024-07-15 16:00:00', 'Anniversary package'),
(7, 2, '2024-12-15', 3500.00, 16000.00, 19500.00, 0.00, 19500.00, 'Pending', 'Unpaid', NULL, NULL, 'Planning in progress'),
(8, 3, '2025-01-20', 2500.00, 18600.00, 21100.00, 1000.00, 20100.00, 'Pending', 'Unpaid', NULL, NULL, 'Conference booking'),
(9, 4, '2024-12-31', 2000.00, 10500.00, 12500.00, 0.00, 12500.00, 'Confirmed', 'Paid', 1, '2024-08-01 13:30:00', 'NYE celebration'),
(10, 5, '2024-05-25', 4500.00, 3300.00, 7800.00, 300.00, 7500.00, 'Completed', 'Paid', 2, '2024-03-01 10:00:00', 'Baby shower completed');

-- -----------------------------------------------------------------------------
-- 6.8 STAFF (2 staff members)
-- -----------------------------------------------------------------------------
INSERT INTO Staff (user_id, employee_code, department, position, hire_date, hourly_rate, specialization, is_active) VALUES
(9, 'EMP001', 'Operations', 'Event Coordinator', '2022-01-15', 35.00, 'Wedding Planning, Corporate Events', TRUE),
(10, 'EMP002', 'Operations', 'Event Manager', '2021-06-01', 45.00, 'Large Scale Events, Conferences', TRUE);

-- -----------------------------------------------------------------------------
-- 6.9 EVENT_STAFF (Assigning staff to events)
-- -----------------------------------------------------------------------------
INSERT INTO Event_Staff (event_id, staff_id, role_assigned, assigned_hours, hourly_rate, status) VALUES
(1, 1, 'Wedding Coordinator', 10.00, 35.00, 'Confirmed'),
(1, 2, 'Event Supervisor', 8.00, 45.00, 'Confirmed'),
(2, 2, 'Corporate Event Manager', 6.00, 45.00, 'Confirmed'),
(4, 1, 'Party Coordinator', 8.00, 35.00, 'Confirmed'),
(10, 1, 'Shower Coordinator', 5.00, 35.00, 'Completed');

-- -----------------------------------------------------------------------------
-- 6.10 PAYMENTS (Multiple payments per booking)
-- -----------------------------------------------------------------------------
INSERT INTO Payment (booking_id, amount, payment_method, payment_type, transaction_id, status, processed_by, notes) VALUES
-- Booking 1 (Wedding) - Fully paid
(1, 5000.00, 'Credit Card', 'Deposit', 'TXN001', 'Completed', 1, 'Initial deposit'),
(1, 10000.00, 'Credit Card', 'Installment', 'TXN002', 'Completed', 1, 'Second payment'),
(1, 11000.00, 'Bank Transfer', 'Full Payment', 'TXN003', 'Completed', 2, 'Final payment'),
-- Booking 2 (Corporate Gala) - Partially paid
(2, 10000.00, 'Bank Transfer', 'Deposit', 'TXN004', 'Completed', 1, 'Corporate deposit'),
(2, 5000.00, 'Credit Card', 'Installment', 'TXN005', 'Completed', 2, 'Partial payment'),
-- Booking 3 (Family Reunion) - Fully paid
(3, 3000.00, 'Credit Card', 'Deposit', 'TXN006', 'Completed', 1, 'Deposit'),
(3, 6500.00, 'Cash', 'Full Payment', 'TXN007', 'Completed', 2, 'Balance paid in cash'),
-- Booking 4 (Birthday) - Fully paid
(4, 4000.00, 'Credit Card', 'Deposit', 'TXN008', 'Completed', 1, 'Birthday deposit'),
(4, 7000.00, 'Credit Card', 'Full Payment', 'TXN009', 'Completed', 1, 'Final payment'),
-- Booking 6 (Anniversary) - Partially paid
(6, 5000.00, 'Credit Card', 'Deposit', 'TXN010', 'Completed', 2, 'Anniversary deposit'),
-- Booking 9 (NYE Party) - Fully paid
(9, 5000.00, 'Credit Card', 'Deposit', 'TXN011', 'Completed', 1, 'NYE deposit'),
(9, 7500.00, 'Credit Card', 'Full Payment', 'TXN012', 'Completed', 1, 'Balance'),
-- Booking 10 (Baby Shower) - Fully paid
(10, 2500.00, 'Credit Card', 'Deposit', 'TXN013', 'Completed', 2, 'Shower deposit'),
(10, 5000.00, 'Credit Card', 'Full Payment', 'TXN014', 'Completed', 2, 'Final payment');

-- -----------------------------------------------------------------------------
-- 6.11 REVIEWS (Customer feedback)
-- -----------------------------------------------------------------------------
INSERT INTO Review (event_id, client_id, vendor_id, venue_id, overall_rating, venue_rating, vendor_rating, service_rating, staff_rating, review_title, review_text, would_recommend, is_public) VALUES
(1, 3, NULL, 1, 5, 5, NULL, 5, 5, 'Perfect Wedding Venue!', 'The Grand Ballroom was absolutely stunning for our wedding. Everything was perfect!', TRUE, TRUE),
(1, 3, 1, NULL, 5, NULL, 5, 5, NULL, 'Amazing Food!', 'Gourmet Delights exceeded our expectations. Guests are still talking about the food!', TRUE, TRUE),
(2, 4, NULL, 2, 4, 4, NULL, 4, 5, 'Great Corporate Venue', 'Seaside Garden provided a beautiful setting for our gala. Professional staff.', TRUE, TRUE),
(4, 6, NULL, 4, 5, 5, NULL, 5, 5, 'Best Birthday Ever!', 'Urban Loft was the perfect venue for my 50th. Amazing atmosphere!', TRUE, TRUE),
(10, 6, NULL, 5, 5, 5, NULL, 5, 5, 'Beautiful Baby Shower', 'Royal Garden made our baby shower so special. Highly recommend!', TRUE, TRUE),
(10, 6, 7, NULL, 5, NULL, 5, 5, NULL, 'Gorgeous Flowers', 'Floral Fantasy created the most beautiful arrangements!', TRUE, TRUE);

-- -----------------------------------------------------------------------------
-- 6.12 VENUE_AVAILABILITY (Pre-populate some dates)
-- -----------------------------------------------------------------------------
INSERT INTO Venue_Availability (venue_id, availability_date, is_available, reason) VALUES
(1, '2024-06-15', FALSE, 'Booked for Johnson Wedding'),
(2, '2024-07-20', FALSE, 'Booked for TechCorp Gala'),
(3, '2024-08-10', FALSE, 'Booked for Brown Family Reunion'),
(4, '2024-09-05', FALSE, 'Booked for Martinez Birthday'),
(5, '2024-10-12', FALSE, 'Booked for Anderson Product Launch'),
(1, '2024-11-20', FALSE, 'Booked for Taylor Anniversary'),
(4, '2024-12-31', FALSE, 'Booked for Wilson NYE Party'),
(5, '2024-05-25', FALSE, 'Booked for Martinez Baby Shower');

-- =============================================================================
-- SECTION 7: COMPLEX QUERIES FOR REPORTING & ANALYTICS
-- =============================================================================

-- -----------------------------------------------------------------------------
-- 7.1 5-Table Join: Complete Event Details
-- -----------------------------------------------------------------------------
-- Query to get complete event information with client, venue, services, and payments
SELECT 
    e.event_id,
    e.event_name,
    e.event_type,
    e.event_date,
    CONCAT(u.first_name, ' ', u.last_name) AS client_name,
    u.email AS client_email,
    v.venue_name,
    v.city AS venue_city,
    b.booking_status,
    b.final_amount AS total_cost,
    b.payment_status,
    COALESCE(SUM(p.amount), 0) AS amount_paid,
    (b.final_amount - COALESCE(SUM(CASE WHEN p.status = 'Completed' AND p.payment_type != 'Refund' THEN p.amount ELSE 0 END), 0)) AS balance_due,
    COUNT(DISTINCT es.event_service_id) AS services_count,
    COUNT(DISTINCT est.staff_id) AS staff_assigned
FROM Event e
JOIN User u ON e.client_id = u.user_id
LEFT JOIN Venue v ON e.venue_id = v.venue_id
LEFT JOIN Booking b ON e.event_id = b.event_id
LEFT JOIN Payment p ON b.booking_id = p.booking_id AND p.status = 'Completed'
LEFT JOIN Event_Service es ON e.event_id = es.event_id AND es.status != 'Cancelled'
LEFT JOIN Event_Staff est ON e.event_id = est.event_id AND est.status != 'Cancelled'
WHERE e.deleted_at IS NULL
GROUP BY e.event_id, e.event_name, e.event_type, e.event_date, 
         u.first_name, u.last_name, u.email, v.venue_name, v.city,
         b.booking_status, b.final_amount, b.payment_status
ORDER BY e.event_date;

-- -----------------------------------------------------------------------------
-- 7.2 Revenue Analytics: Monthly Revenue Report
-- -----------------------------------------------------------------------------
SELECT 
    DATE_FORMAT(p.payment_date, '%Y-%m') AS month,
    COUNT(DISTINCT p.booking_id) AS bookings_with_payments,
    COUNT(p.payment_id) AS total_transactions,
    SUM(CASE WHEN p.payment_type = 'Deposit' THEN p.amount ELSE 0 END) AS deposit_revenue,
    SUM(CASE WHEN p.payment_type = 'Installment' THEN p.amount ELSE 0 END) AS installment_revenue,
    SUM(CASE WHEN p.payment_type = 'Full Payment' THEN p.amount ELSE 0 END) AS full_payment_revenue,
    SUM(CASE WHEN p.payment_type = 'Refund' THEN p.amount ELSE 0 END) AS refunds,
    SUM(CASE WHEN p.payment_type != 'Refund' THEN p.amount ELSE 0 END) AS gross_revenue,
    SUM(p.amount) AS net_revenue,
    AVG(p.amount) AS avg_transaction
FROM Payment p
WHERE p.status = 'Completed'
GROUP BY DATE_FORMAT(p.payment_date, '%Y-%m')
ORDER BY month;

-- -----------------------------------------------------------------------------
-- 7.3 Most Popular Venue Analysis
-- -----------------------------------------------------------------------------
SELECT 
    v.venue_id,
    v.venue_name,
    v.city,
    v.capacity,
    COUNT(b.booking_id) AS total_bookings,
    COUNT(CASE WHEN b.booking_status = 'Completed' THEN 1 END) AS completed_events,
    COUNT(CASE WHEN b.booking_status = 'Confirmed' THEN 1 END) AS upcoming_events,
    SUM(b.final_amount) AS total_revenue_generated,
    AVG(r.overall_rating) AS avg_rating,
    COUNT(r.review_id) AS review_count
FROM Venue v
LEFT JOIN Booking b ON v.venue_id = b.venue_id AND b.booking_status != 'Cancelled'
LEFT JOIN Event e ON b.event_id = e.event_id
LEFT JOIN Review r ON e.event_id = r.event_id AND r.venue_id = v.venue_id
WHERE v.deleted_at IS NULL
GROUP BY v.venue_id, v.venue_name, v.city, v.capacity
ORDER BY total_bookings DESC, total_revenue_generated DESC;

-- -----------------------------------------------------------------------------
-- 7.4 Top Vendor by Revenue (with Subquery)
-- -----------------------------------------------------------------------------
SELECT 
    v.vendor_id,
    v.vendor_name,
    v.business_type,
    v.rating,
    COUNT(DISTINCT es.event_id) AS events_served,
    SUM(es.total_price) AS total_revenue,
    AVG(es.total_price) AS avg_order_value,
    (SELECT COUNT(*) FROM Service s WHERE s.vendor_id = v.vendor_id) AS total_services_offered
FROM Vendor v
JOIN Service s ON v.vendor_id = s.vendor_id
JOIN Event_Service es ON s.service_id = es.service_id
WHERE es.status != 'Cancelled'
  AND v.deleted_at IS NULL
GROUP BY v.vendor_id, v.vendor_name, v.business_type, v.rating
ORDER BY total_revenue DESC;

-- -----------------------------------------------------------------------------
-- 7.5 Client Spending Ranking (Correlated Subquery)
-- -----------------------------------------------------------------------------
SELECT 
    u.user_id,
    CONCAT(u.first_name, ' ', u.last_name) AS client_name,
    u.email,
    u.city,
    COUNT(DISTINCT e.event_id) AS total_events,
    COUNT(DISTINCT b.booking_id) AS total_bookings,
    SUM(b.final_amount) AS total_spent,
    AVG(b.final_amount) AS avg_event_cost,
    (SELECT SUM(p.amount) 
     FROM Payment p 
     JOIN Booking b2 ON p.booking_id = b2.booking_id 
     JOIN Event e2 ON b2.event_id = e2.event_id 
     WHERE e2.client_id = u.user_id AND p.status = 'Completed') AS total_paid,
    MAX(e.event_date) AS last_event_date,
    (SELECT COUNT(*) FROM Event e3 WHERE e3.client_id = u.user_id AND e3.status = 'Completed') AS completed_events
FROM User u
JOIN Event e ON u.user_id = e.client_id
LEFT JOIN Booking b ON e.event_id = b.event_id AND b.booking_status != 'Cancelled'
WHERE u.role = 'Client' AND u.deleted_at IS NULL
GROUP BY u.user_id, u.first_name, u.last_name, u.email, u.city
ORDER BY total_spent DESC;

-- -----------------------------------------------------------------------------
-- 7.6 Event Type Popularity Analysis
-- -----------------------------------------------------------------------------
SELECT 
    e.event_type,
    COUNT(DISTINCT e.event_id) AS total_events,
    COUNT(DISTINCT CASE WHEN e.status = 'Completed' THEN e.event_id END) AS completed,
    COUNT(DISTINCT CASE WHEN e.status = 'Confirmed' THEN e.event_id END) AS confirmed,
    COUNT(DISTINCT CASE WHEN e.status = 'Planning' THEN e.event_id END) AS planning,
    AVG(e.expected_guests) AS avg_guests,
    AVG(b.final_amount) AS avg_budget,
    SUM(b.final_amount) AS total_revenue,
    AVG(DATEDIFF(e.event_date, e.created_at)) AS avg_planning_days
FROM Event e
LEFT JOIN Booking b ON e.event_id = b.event_id AND b.booking_status != 'Cancelled'
WHERE e.deleted_at IS NULL
GROUP BY e.event_type
ORDER BY total_events DESC;

-- -----------------------------------------------------------------------------
-- 7.7 Monthly Booking Growth Analysis
-- -----------------------------------------------------------------------------
SELECT 
    DATE_FORMAT(b.created_at, '%Y-%m') AS month,
    COUNT(b.booking_id) AS new_bookings,
    COUNT(CASE WHEN b.booking_status = 'Confirmed' THEN 1 END) AS confirmed_bookings,
    COUNT(CASE WHEN b.booking_status = 'Pending' THEN 1 END) AS pending_bookings,
    COUNT(CASE WHEN b.booking_status = 'Cancelled' THEN 1 END) AS cancelled_bookings,
    SUM(b.final_amount) AS booking_value,
    LAG(COUNT(b.booking_id)) OVER (ORDER BY DATE_FORMAT(b.created_at, '%Y-%m')) AS prev_month_bookings,
    COUNT(b.booking_id) - LAG(COUNT(b.booking_id)) OVER (ORDER BY DATE_FORMAT(b.created_at, '%Y-%m')) AS booking_growth,
    ROUND(
        (COUNT(b.booking_id) - LAG(COUNT(b.booking_id)) OVER (ORDER BY DATE_FORMAT(b.created_at, '%Y-%m'))) * 100.0 / 
        NULLIF(LAG(COUNT(b.booking_id)) OVER (ORDER BY DATE_FORMAT(b.created_at, '%Y-%m')), 0), 
        2
    ) AS growth_percentage
FROM Booking b
GROUP BY DATE_FORMAT(b.created_at, '%Y-%m')
ORDER BY month;

-- -----------------------------------------------------------------------------
-- 7.8 Vendor Performance Report
-- -----------------------------------------------------------------------------
SELECT 
    v.vendor_id,
    v.vendor_name,
    v.business_type,
    v.pricing_tier,
    COUNT(DISTINCT es.event_service_id) AS total_assignments,
    COUNT(DISTINCT CASE WHEN es.status = 'Delivered' THEN es.event_service_id END) AS completed_assignments,
    COUNT(DISTINCT CASE WHEN es.status = 'Confirmed' THEN es.event_service_id END) AS pending_assignments,
    SUM(es.total_price) AS total_revenue,
    AVG(r.vendor_rating) AS avg_customer_rating,
    COUNT(DISTINCT r.review_id) AS review_count,
    ROUND(
        COUNT(DISTINCT CASE WHEN es.status = 'Delivered' THEN es.event_service_id END) * 100.0 / 
        NULLIF(COUNT(DISTINCT es.event_service_id), 0), 
        2
    ) AS completion_rate
FROM Vendor v
LEFT JOIN Service s ON v.vendor_id = s.vendor_id
LEFT JOIN Event_Service es ON s.service_id = es.service_id
LEFT JOIN Review r ON v.vendor_id = r.vendor_id
WHERE v.deleted_at IS NULL
GROUP BY v.vendor_id, v.vendor_name, v.business_type, v.pricing_tier
ORDER BY total_revenue DESC;

-- -----------------------------------------------------------------------------
-- 7.9 Customer Retention Analysis
-- -----------------------------------------------------------------------------
SELECT 
    'One-time Customers' AS customer_type,
    COUNT(DISTINCT u.user_id) AS customer_count,
    ROUND(COUNT(DISTINCT u.user_id) * 100.0 / (SELECT COUNT(DISTINCT client_id) FROM Event), 2) AS percentage
FROM User u
JOIN Event e ON u.user_id = e.client_id
LEFT JOIN Event e2 ON u.user_id = e2.client_id AND e2.event_id != e.event_id
WHERE u.role = 'Client' AND e2.event_id IS NULL

UNION ALL

SELECT 
    'Repeat Customers' AS customer_type,
    COUNT(DISTINCT u.user_id) AS customer_count,
    ROUND(COUNT(DISTINCT u.user_id) * 100.0 / (SELECT COUNT(DISTINCT client_id) FROM Event), 2) AS percentage
FROM User u
JOIN Event e ON u.user_id = e.client_id
JOIN Event e2 ON u.user_id = e2.client_id AND e2.event_id != e.event_id
WHERE u.role = 'Client'

UNION ALL

SELECT 
    'VIP Customers (3+ Events)' AS customer_type,
    COUNT(DISTINCT u.user_id) AS customer_count,
    ROUND(COUNT(DISTINCT u.user_id) * 100.0 / (SELECT COUNT(DISTINCT client_id) FROM Event), 2) AS percentage
FROM User u
JOIN Event e ON u.user_id = e.client_id
WHERE u.role = 'Client'
GROUP BY u.user_id
HAVING COUNT(e.event_id) >= 3;

-- -----------------------------------------------------------------------------
-- 7.10 Peak Booking Season Analysis
-- -----------------------------------------------------------------------------
SELECT 
    MONTHNAME(e.event_date) AS month_name,
    MONTH(e.event_date) AS month_num,
    COUNT(e.event_id) AS total_events,
    COUNT(DISTINCT e.client_id) AS unique_clients,
    SUM(b.final_amount) AS total_revenue,
    AVG(b.final_amount) AS avg_event_value,
    AVG(e.expected_guests) AS avg_guests,
    CASE 
        WHEN MONTH(e.event_date) IN (6, 7, 8) THEN 'Summer Peak'
        WHEN MONTH(e.event_date) IN (12, 1, 2) THEN 'Winter Peak'
        WHEN MONTH(e.event_date) IN (3, 4, 5) THEN 'Spring'
        ELSE 'Fall'
    END AS season
FROM Event e
LEFT JOIN Booking b ON e.event_id = b.event_id AND b.booking_status != 'Cancelled'
WHERE e.deleted_at IS NULL
GROUP BY MONTH(e.event_date), MONTHNAME(e.event_date)
ORDER BY month_num;

-- -----------------------------------------------------------------------------
-- 7.11 Revenue Breakdown by Service Type
-- -----------------------------------------------------------------------------
SELECT 
    v.business_type AS service_category,
    COUNT(DISTINCT es.event_service_id) AS bookings,
    SUM(es.quantity) AS total_units_sold,
    SUM(es.total_price) AS total_revenue,
    AVG(es.unit_price) AS avg_unit_price,
    AVG(es.total_price) AS avg_booking_value,
    MIN(es.total_price) AS min_booking,
    MAX(es.total_price) AS max_booking
FROM Event_Service es
JOIN Service s ON es.service_id = s.service_id
JOIN Vendor v ON s.vendor_id = v.vendor_id
WHERE es.status != 'Cancelled'
GROUP BY v.business_type
ORDER BY total_revenue DESC;

-- -----------------------------------------------------------------------------
-- 7.12 Outstanding Payments Report
-- -----------------------------------------------------------------------------
SELECT 
    b.booking_id,
    e.event_name,
    e.event_date,
    CONCAT(u.first_name, ' ', u.last_name) AS client_name,
    u.email AS client_email,
    u.phone AS client_phone,
    b.final_amount AS total_due,
    COALESCE(SUM(CASE WHEN p.status = 'Completed' AND p.payment_type != 'Refund' THEN p.amount ELSE 0 END), 0) AS amount_paid,
    b.final_amount - COALESCE(SUM(CASE WHEN p.status = 'Completed' AND p.payment_type != 'Refund' THEN p.amount ELSE 0 END), 0) AS balance_due,
    DATEDIFF(CURDATE(), MAX(p.payment_date)) AS days_since_last_payment,
    CASE 
        WHEN DATEDIFF(e.event_date, CURDATE()) < 7 THEN 'Urgent'
        WHEN DATEDIFF(e.event_date, CURDATE()) < 30 THEN 'Due Soon'
        ELSE 'Normal'
    END AS priority
FROM Booking b
JOIN Event e ON b.event_id = e.event_id
JOIN User u ON e.client_id = u.user_id
LEFT JOIN Payment p ON b.booking_id = p.booking_id
WHERE b.booking_status != 'Cancelled'
  AND b.payment_status != 'Paid'
GROUP BY b.booking_id, e.event_name, e.event_date, u.first_name, u.last_name, u.email, u.phone, b.final_amount
HAVING balance_due > 0
ORDER BY priority DESC, e.event_date;

-- =============================================================================
-- SECTION 8: VIEWS FOR COMMON QUERIES
-- =============================================================================

-- -----------------------------------------------------------------------------
-- 8.1 View: Active Events Overview
-- -----------------------------------------------------------------------------
CREATE VIEW vw_ActiveEvents AS
SELECT 
    e.event_id,
    e.event_name,
    e.event_type,
    e.event_date,
    e.status AS event_status,
    CONCAT(u.first_name, ' ', u.last_name) AS client_name,
    v.venue_name,
    b.booking_status,
    b.payment_status,
    b.final_amount,
    DATEDIFF(e.event_date, CURDATE()) AS days_until_event
FROM Event e
JOIN User u ON e.client_id = u.user_id
LEFT JOIN Venue v ON e.venue_id = v.venue_id
LEFT JOIN Booking b ON e.event_id = b.event_id
WHERE e.deleted_at IS NULL
  AND e.status NOT IN ('Cancelled', 'Completed');

-- -----------------------------------------------------------------------------
-- 8.2 View: Revenue Summary
-- -----------------------------------------------------------------------------
CREATE VIEW vw_RevenueSummary AS
SELECT 
    DATE_FORMAT(p.payment_date, '%Y-%m') AS month,
    COUNT(DISTINCT p.booking_id) AS bookings,
    SUM(CASE WHEN p.payment_type != 'Refund' THEN p.amount ELSE 0 END) AS gross_revenue,
    SUM(CASE WHEN p.payment_type = 'Refund' THEN p.amount ELSE 0 END) AS refunds,
    SUM(p.amount) AS net_revenue,
    COUNT(p.payment_id) AS transactions
FROM Payment p
WHERE p.status = 'Completed'
GROUP BY DATE_FORMAT(p.payment_date, '%Y-%m');

-- -----------------------------------------------------------------------------
-- 8.3 View: Vendor Performance
-- -----------------------------------------------------------------------------
CREATE VIEW vw_VendorPerformance AS
SELECT 
    v.vendor_id,
    v.vendor_name,
    v.business_type,
    v.rating,
    COUNT(DISTINCT es.event_id) AS events_served,
    SUM(es.total_price) AS total_revenue,
    AVG(r.vendor_rating) AS avg_review_rating
FROM Vendor v
LEFT JOIN Service s ON v.vendor_id = s.vendor_id
LEFT JOIN Event_Service es ON s.service_id = es.service_id AND es.status != 'Cancelled'
LEFT JOIN Review r ON v.vendor_id = r.vendor_id
WHERE v.deleted_at IS NULL
GROUP BY v.vendor_id, v.vendor_name, v.business_type, v.rating;

-- =============================================================================
-- SECTION 9: FUNCTIONS
-- =============================================================================

DELIMITER //

-- -----------------------------------------------------------------------------
-- 9.1 Function: Calculate Event Total Cost
-- -----------------------------------------------------------------------------
CREATE FUNCTION fn_CalculateEventTotal(p_event_id INT) 
RETURNS DECIMAL(15, 2)
DETERMINISTIC
READS SQL DATA
BEGIN
    DECLARE v_venue_cost DECIMAL(12, 2) DEFAULT 0;
    DECLARE v_services_cost DECIMAL(12, 2) DEFAULT 0;
    DECLARE v_staff_cost DECIMAL(12, 2) DEFAULT 0;
    
    SELECT venue_cost INTO v_venue_cost 
    FROM Booking WHERE event_id = p_event_id;
    
    SELECT COALESCE(SUM(total_price), 0) INTO v_services_cost
    FROM Event_Service 
    WHERE event_id = p_event_id AND status != 'Cancelled';
    
    SELECT COALESCE(SUM(total_cost), 0) INTO v_staff_cost
    FROM Event_Staff 
    WHERE event_id = p_event_id AND status != 'Cancelled';
    
    RETURN COALESCE(v_venue_cost, 0) + v_services_cost + v_staff_cost;
END //

-- -----------------------------------------------------------------------------
-- 9.2 Function: Get Client Total Spending
-- -----------------------------------------------------------------------------
CREATE FUNCTION fn_GetClientTotalSpending(p_client_id INT)
RETURNS DECIMAL(15, 2)
DETERMINISTIC
READS SQL DATA
BEGIN
    DECLARE v_total DECIMAL(15, 2);
    
    SELECT COALESCE(SUM(b.final_amount), 0) INTO v_total
    FROM Booking b
    JOIN Event e ON b.event_id = e.event_id
    WHERE e.client_id = p_client_id
      AND b.booking_status != 'Cancelled';
    
    RETURN v_total;
END //

-- -----------------------------------------------------------------------------
-- 9.3 Function: Check Venue Availability
-- -----------------------------------------------------------------------------
CREATE FUNCTION fn_IsVenueAvailable(p_venue_id INT, p_date DATE)
RETURNS BOOLEAN
DETERMINISTIC
READS SQL DATA
BEGIN
    DECLARE v_booked INT DEFAULT 0;
    
    SELECT COUNT(*) INTO v_booked
    FROM Booking
    WHERE venue_id = p_venue_id 
      AND event_date = p_date
      AND booking_status NOT IN ('Cancelled');
    
    RETURN v_booked = 0;
END //

DELIMITER ;

-- =============================================================================
-- SECTION 10: INITIAL DATA UPDATES (Post-Insert Calculations)
-- =============================================================================

-- Update Event total_cost based on calculated values
UPDATE Event e
SET total_cost = (
    SELECT COALESCE(b.venue_cost, 0) + COALESCE(SUM(es.total_price), 0) + COALESCE(SUM(est.total_cost), 0)
    FROM Booking b
    LEFT JOIN Event_Service es ON b.event_id = es.event_id AND es.status != 'Cancelled'
    LEFT JOIN Event_Staff est ON b.event_id = est.event_id AND est.status != 'Cancelled'
    WHERE b.event_id = e.event_id
    GROUP BY b.booking_id
)
WHERE e.event_id IN (SELECT event_id FROM Booking);

-- =============================================================================
-- END OF EVENT PLANNER DATABASE SYSTEM
-- =============================================================================
