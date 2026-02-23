# Event Planner Database System
## Complete Documentation & Design Guide

---

## Table of Contents
1. [Project Overview](#1-project-overview)
2. [Entity-Relationship Diagram](#2-entity-relationship-diagram)
3. [Database Normalization](#3-database-normalization)
4. [Table Schema Details](#4-table-schema-details)
5. [Relationships Explained](#5-relationships-explained)
6. [Stored Procedures](#6-stored-procedures)
7. [Triggers](#7-triggers)
8. [Complex Queries](#8-complex-queries)
9. [Indexing Strategy](#9-indexing-strategy)
10. [Reports & Analytics](#10-reports--analytics)
11. [Advanced Features](#11-advanced-features)
12. [Project Architecture](#12-project-architecture)
13. [Limitations & Future Enhancements](#13-limitations--future-enhancements)

---

## 1. Project Overview

### 1.1 System Description
The Event Planner Database System is a comprehensive, industry-level database solution for managing event planning operations. It simulates a real-world event management platform similar to professional services like Cvent, Eventbrite Enterprise, or WeddingWire.

### 1.2 Core Features
- **User Management**: Clients, Admins, and Staff with role-based access
- **Event Planning**: Complete event lifecycle management
- **Venue Management**: Venue catalog with availability tracking
- **Vendor Services**: Service catalog with pricing and ratings
- **Booking System**: End-to-end booking with payment tracking
- **Staff Assignment**: Event staff allocation and cost tracking
- **Review System**: Customer feedback and rating system
- **Audit Trail**: Complete change tracking for compliance

### 1.3 Business Entities
| Entity | Description | Records (Sample) |
|--------|-------------|------------------|
| User | Clients, Admins, Staff | 10 |
| Venue | Event locations | 5 |
| Vendor | Service providers | 8 |
| Service | Individual services offered | 16 |
| Event | Planned events | 10 |
| Booking | Booking transactions | 10 |
| Payment | Payment records | 14 |
| Review | Customer feedback | 6 |

---

## 2. Entity-Relationship Diagram

### 2.1 ASCII ER Diagram

```
┌─────────────────┐       ┌─────────────────┐       ┌─────────────────┐
│      User       │       │     Staff       │       │     Venue       │
├─────────────────┤       ├─────────────────┤       ├─────────────────┤
│ PK user_id      │◄──────┤ PK staff_id     │       │ PK venue_id     │
│    first_name   │   1:1 │ FK user_id      │       │    venue_name   │
│    last_name    │       │    employee_code│       │    capacity     │
│    email (UQ)   │       │    department   │       │    price_per_day│
│    role (ENUM)  │       │    position     │       │    status       │
│    status       │       │    hourly_rate  │       └────────┬────────┘
└────────┬────────┘       └─────────────────┘                │
         │                                                   │
         │ 1:N                                               │ 1:N
         │                                                   │
         ▼                                                   ▼
┌─────────────────┐       ┌─────────────────┐       ┌─────────────────┐
│     Event       │◄─────►│    Booking      │       │Venue_Availability│
├─────────────────┤   1:1 ├─────────────────┤       ├─────────────────┤
│ PK event_id     │       │ PK booking_id   │       │ PK availability_│
│ FK client_id    │       │ FK event_id (UQ)│       │ FK venue_id     │
│ FK venue_id     │       │ FK venue_id     │       │    availability_│
│    event_name   │       │    event_date   │       │    is_available │
│    event_type   │       │    venue_cost   │       └─────────────────┘
│    event_date   │       │    services_cost│
│    status       │       │    total_amount │
└────────┬────────┘       │    final_amount │
         │                │    booking_status
         │ N:M            │    payment_status
         │                └────────┬────────┘
         │                         │
         ▼                         │ 1:N
┌─────────────────┐                ▼
│  Event_Service  │       ┌─────────────────┐
├─────────────────┤       │    Payment      │
│ PK event_service│       ├─────────────────┤
│ FK event_id     │       │ PK payment_id   │
│ FK service_id   │       │ FK booking_id   │
│    quantity     │       │    amount       │
│    unit_price   │       │    payment_method│
│    total_price  │       │    payment_type │
│    status       │       │    status       │
└────────┬────────┘       └─────────────────┘
         │
         │ N:1
         ▼
┌─────────────────┐       ┌─────────────────┐
│    Service      │◄─────►│     Vendor      │
├─────────────────┤   N:1 ├─────────────────┤
│ PK service_id   │       │ PK vendor_id    │
│ FK vendor_id    │       │    vendor_name  │
│    service_name │       │    business_type│
│    base_price   │       │    rating       │
│    price_type   │       │    pricing_tier │
│    is_active    │       │    status       │
└─────────────────┘       └────────┬────────┘
                                   │
                                   │ 1:N (indirect via Review)
                                   ▼
┌─────────────────┐       ┌─────────────────┐
│   Event_Staff   │       │     Review      │
├─────────────────┤       ├─────────────────┤
│ PK event_staff_id│      │ PK review_id    │
│ FK event_id     │       │ FK event_id     │
│ FK staff_id     │       │ FK client_id    │
│    role_assigned│       │ FK vendor_id    │
│    assigned_hrs │       │ FK venue_id     │
│    total_cost   │       │    overall_rating│
└─────────────────┘       │    review_text  │
                          │    created_at   │
                          └─────────────────┘
                          
┌─────────────────┐
│   Audit_Log     │
├─────────────────┤
│ PK audit_id     │
│    table_name   │
│    record_id    │
│    action       │
│    old_values   │
│    new_values   │
│    performed_by │
│    performed_at │
└─────────────────┘
```

### 2.2 Entity Descriptions

#### User Entity
- **Purpose**: Stores all system users (Clients, Admins, Staff)
- **Primary Key**: `user_id` (AUTO_INCREMENT)
- **Unique Constraints**: `email`
- **Soft Delete**: `deleted_at` timestamp

#### Venue Entity
- **Purpose**: Event location catalog
- **Primary Key**: `venue_id`
- **Key Attributes**: capacity, price_per_day, amenities (JSON)
- **Soft Delete**: `deleted_at` timestamp

#### Vendor Entity
- **Purpose**: Service provider directory
- **Primary Key**: `vendor_id`
- **Key Attributes**: business_type, rating, pricing_tier
- **Soft Delete**: `deleted_at` timestamp

#### Service Entity
- **Purpose**: Individual services offered by vendors
- **Primary Key**: `service_id`
- **Foreign Key**: `vendor_id` → Vendor
- **Key Attributes**: base_price, price_type

#### Event Entity
- **Purpose**: Core event information
- **Primary Key**: `event_id`
- **Foreign Keys**: `client_id` → User, `venue_id` → Venue
- **Key Attributes**: event_date, expected_guests, budget, total_cost

#### Booking Entity
- **Purpose**: Booking transaction record
- **Primary Key**: `booking_id`
- **Foreign Keys**: `event_id` → Event, `venue_id` → Venue
- **Key Attributes**: venue_cost, services_cost, final_amount, booking_status

#### Payment Entity
- **Purpose**: Payment transaction records
- **Primary Key**: `payment_id`
- **Foreign Key**: `booking_id` → Booking
- **Key Attributes**: amount, payment_method, payment_type, status

#### Event_Service Entity (Junction)
- **Purpose**: Links Events to Services (M:N relationship)
- **Primary Key**: `event_service_id`
- **Foreign Keys**: `event_id` → Event, `service_id` → Service
- **Unique Constraint**: (event_id, service_id)

#### Staff Entity
- **Purpose**: Staff member details
- **Primary Key**: `staff_id`
- **Foreign Key**: `user_id` → User (1:1)
- **Key Attributes**: department, position, hourly_rate

#### Event_Staff Entity (Junction)
- **Purpose**: Assigns Staff to Events (M:N relationship)
- **Primary Key**: `event_staff_id`
- **Foreign Keys**: `event_id` → Event, `staff_id` → Staff
- **Unique Constraint**: (event_id, staff_id)

#### Review Entity
- **Purpose**: Customer feedback and ratings
- **Primary Key**: `review_id`
- **Foreign Keys**: `event_id` → Event, `client_id` → User, `vendor_id` → Vendor, `venue_id` → Venue

---

## 3. Database Normalization

### 3.1 First Normal Form (1NF)
**Requirements**: Atomic values, no repeating groups

**Compliance Evidence**:
- All columns contain atomic (indivisible) values
- No arrays or lists stored in columns (except JSON for flexible data like `amenities`)
- Each table has a primary key
- Example: `User` table has separate `first_name` and `last_name` instead of a single `name` field

### 3.2 Second Normal Form (2NF)
**Requirements**: 1NF + No partial dependencies

**Compliance Evidence**:
- All non-key attributes depend on the entire primary key
- Junction tables (Event_Service, Event_Staff) only contain foreign keys and relationship attributes
- Example: In `Booking`, `venue_cost` depends on `booking_id`, not partially on any component

### 3.3 Third Normal Form (3NF)
**Requirements**: 2NF + No transitive dependencies

**Compliance Evidence**:
- No non-key attribute depends on another non-key attribute
- `total_cost` in Event is calculated, not stored redundantly
- Vendor details are in `Vendor` table, not duplicated in `Service`
- Venue details are in `Venue` table, not duplicated in `Booking`

### 3.4 Normalization Summary Table

| Table | 1NF | 2NF | 3NF | Notes |
|-------|-----|-----|-----|-------|
| User | ✓ | ✓ | ✓ | Atomic fields, no transitive deps |
| Venue | ✓ | ✓ | ✓ | Amenities as JSON is acceptable flexibility |
| Vendor | ✓ | ✓ | ✓ | Rating stored (denormalized for performance) |
| Service | ✓ | ✓ | ✓ | References Vendor, no transitive deps |
| Event | ✓ | ✓ | ✓ | total_cost is calculated field |
| Booking | ✓ | ✓ | ✓ | All costs directly related to booking |
| Payment | ✓ | ✓ | ✓ | Directly related to booking |
| Event_Service | ✓ | ✓ | ✓ | Junction table, proper 2NF |
| Staff | ✓ | ✓ | ✓ | References User, no transitive deps |
| Event_Staff | ✓ | ✓ | ✓ | Junction table with calculated field |
| Review | ✓ | ✓ | ✓ | Multiple FKs, no transitive deps |

---

## 4. Table Schema Details

### 4.1 User Table
```sql
CREATE TABLE User (
    user_id         INT PRIMARY KEY AUTO_INCREMENT,
    first_name      VARCHAR(50) NOT NULL,
    last_name       VARCHAR(50) NOT NULL,
    email           VARCHAR(100) NOT NULL UNIQUE,
    password_hash   VARCHAR(255) NOT NULL,
    phone           VARCHAR(20),
    address         VARCHAR(255),
    city            VARCHAR(50),
    country         VARCHAR(50) DEFAULT 'USA',
    role            ENUM('Admin', 'Client', 'Staff') DEFAULT 'Client',
    status          ENUM('Active', 'Inactive', 'Suspended') DEFAULT 'Active',
    created_at      TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    updated_at      TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
    deleted_at      TIMESTAMP NULL DEFAULT NULL
);
```

**Constraints**:
- NOT NULL: first_name, last_name, email, password_hash
- UNIQUE: email
- ENUM: role, status
- Soft delete via deleted_at

### 4.2 Venue Table
```sql
CREATE TABLE Venue (
    venue_id        INT PRIMARY KEY AUTO_INCREMENT,
    venue_name      VARCHAR(100) NOT NULL,
    description     TEXT,
    address         VARCHAR(255) NOT NULL,
    city            VARCHAR(50) NOT NULL,
    state           VARCHAR(50),
    country         VARCHAR(50) DEFAULT 'USA',
    capacity        INT NOT NULL CHECK (capacity > 0),
    price_per_day   DECIMAL(12, 2) NOT NULL CHECK (price_per_day >= 0),
    amenities       JSON,
    contact_person  VARCHAR(100),
    contact_phone   VARCHAR(20),
    contact_email   VARCHAR(100),
    status          ENUM('Available', 'Maintenance', 'Closed') DEFAULT 'Available',
    created_at      TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    updated_at      TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
    deleted_at      TIMESTAMP NULL DEFAULT NULL
);
```

**Constraints**:
- CHECK: capacity > 0, price_per_day >= 0
- JSON: amenities for flexible storage

### 4.3 Booking Table
```sql
CREATE TABLE Booking (
    booking_id      INT PRIMARY KEY AUTO_INCREMENT,
    event_id        INT NOT NULL UNIQUE,
    venue_id        INT NOT NULL,
    booking_date    TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    event_date      DATE NOT NULL,
    venue_cost      DECIMAL(12, 2) NOT NULL CHECK (venue_cost >= 0),
    services_cost   DECIMAL(12, 2) DEFAULT 0 CHECK (services_cost >= 0),
    total_amount    DECIMAL(12, 2) NOT NULL CHECK (total_amount >= 0),
    discount_amount DECIMAL(12, 2) DEFAULT 0 CHECK (discount_amount >= 0),
    final_amount    DECIMAL(12, 2) NOT NULL CHECK (final_amount >= 0),
    booking_status  ENUM('Pending', 'Confirmed', 'Cancelled', 'Completed') DEFAULT 'Pending',
    payment_status  ENUM('Unpaid', 'Partial', 'Paid', 'Refunded') DEFAULT 'Unpaid',
    confirmed_by    INT,
    confirmed_at    TIMESTAMP NULL,
    cancelled_by    INT,
    cancelled_at    TIMESTAMP NULL,
    cancellation_reason TEXT,
    notes           TEXT,
    created_at      TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    updated_at      TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
    
    FOREIGN KEY (event_id) REFERENCES Event(event_id) ON DELETE CASCADE ON UPDATE CASCADE,
    FOREIGN KEY (venue_id) REFERENCES Venue(venue_id) ON DELETE RESTRICT ON UPDATE CASCADE,
    FOREIGN KEY (confirmed_by) REFERENCES User(user_id) ON DELETE SET NULL ON UPDATE CASCADE,
    FOREIGN KEY (cancelled_by) REFERENCES User(user_id) ON DELETE SET NULL ON UPDATE CASCADE
);
```

**Key Design Decisions**:
- `event_id` is UNIQUE: One booking per event
- `ON DELETE RESTRICT` for venue: Prevent deletion of venues with bookings
- `ON DELETE SET NULL` for user references: Preserve booking history

---

## 5. Relationships Explained

### 5.1 One-to-One (1:1) Relationships

| Relationship | Tables | Implementation |
|--------------|--------|----------------|
| User-Staff | User ↔ Staff | `Staff.user_id` has UNIQUE constraint |
| Event-Booking | Event ↔ Booking | `Booking.event_id` has UNIQUE constraint |

### 5.2 One-to-Many (1:N) Relationships

| Relationship | Parent → Child | Foreign Key |
|--------------|----------------|-------------|
| User → Event | User → Event | `Event.client_id` |
| Venue → Event | Venue → Event | `Event.venue_id` |
| Vendor → Service | Vendor → Service | `Service.vendor_id` |
| Booking → Payment | Booking → Payment | `Payment.booking_id` |
| Event → Review | Event → Review | `Review.event_id` |

### 5.3 Many-to-Many (M:N) Relationships

| Relationship | Junction Table | Foreign Keys |
|--------------|----------------|--------------|
| Event ↔ Service | Event_Service | event_id, service_id |
| Event ↔ Staff | Event_Staff | event_id, staff_id |

### 5.4 Cardinality Summary

```
User (1) ───────< (N) Event
Venue (1) ──────< (N) Event
User (1) ───────< (N) Review
Vendor (1) ─────< (N) Service
Service (N) >───< (M) Event (via Event_Service)
Staff (N) >─────< (M) Event (via Event_Staff)
Event (1) ──────< (1) Booking
Booking (1) ────< (N) Payment
```

---

## 6. Stored Procedures

### 6.1 sp_CreateEventBooking
**Purpose**: Creates a complete event booking with validation

**Parameters**:
| Parameter | Type | Description |
|-----------|------|-------------|
| p_client_id | INT | Client creating the booking |
| p_venue_id | INT | Selected venue |
| p_event_name | VARCHAR(150) | Event name |
| p_event_type | ENUM | Type of event |
| p_description | TEXT | Event description |
| p_event_date | DATE | Event date |
| p_start_time | TIME | Start time |
| p_end_time | TIME | End time |
| p_expected_guests | INT | Expected attendance |
| p_budget | DECIMAL | Client budget |
| p_special_requests | TEXT | Special requirements |

**Output Parameters**:
- `p_event_id`: Created event ID
- `p_booking_id`: Created booking ID
- `p_success`: Boolean success flag
- `p_message`: Status message

**Validation Logic**:
1. Check if client exists and is valid
2. Check venue availability for date
3. Verify venue exists and is active
4. Create event record
5. Create booking record
6. Mark venue as unavailable

**Transaction Handling**: Full transaction with rollback on error

### 6.2 sp_CalculateEventCost
**Purpose**: Calculates total event cost including all components

**Output**:
- Venue cost from Booking
- Services cost from Event_Service
- Staff cost from Event_Staff
- Total calculated cost

**Side Effects**: Updates Event.total_cost and Booking totals

### 6.3 sp_AssignServiceToEvent
**Purpose**: Adds a service to an event with cost recalculation

**Validation**:
- Event exists
- Service exists and is active
- Quantity > 0

**Process**:
1. Validate inputs
2. Get service price
3. Calculate total price
4. Insert Event_Service record
5. Recalculate event costs
6. Log audit entry

### 6.4 sp_GetMonthlyRevenueReport
**Purpose**: Generates monthly revenue analytics

**Output Columns**:
- Month
- Total bookings with payments
- Deposit/Installment/Full payment revenue
- Refund amount
- Gross and net revenue
- Average payment amount

### 6.5 sp_CancelBooking
**Purpose**: Cancels a booking with proper cleanup

**Validation**:
- Booking exists
- Not already cancelled
- Not completed

**Process**:
1. Update booking status to Cancelled
2. Update event status
3. Cancel related services
4. Cancel staff assignments
5. Free venue availability
6. Log audit entry

### 6.6 sp_ProcessPayment
**Purpose**: Records payment and updates payment status

**Features**:
- Supports multiple payment types (Deposit, Installment, Full, Refund)
- Auto-updates booking payment_status
- Auto-confirms booking on first payment

### 6.7 sp_AssignStaffToEvent
**Purpose**: Assigns staff to events with cost tracking

**Validation**:
- Event exists
- Staff exists and is active
- Not already assigned
- Hours > 0

---

## 7. Triggers

### 7.1 trg_PreventDoubleBooking
**Type**: BEFORE INSERT on Booking
**Purpose**: Prevents booking the same venue on the same date

```sql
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
END;
```

### 7.2 trg_UpdatePaymentAfterService
**Type**: AFTER INSERT on Event_Service
**Purpose**: Automatically updates booking totals when service is added

**Logic**:
- Calculates new services cost
- Updates Booking.services_cost
- Updates Booking.total_amount
- Updates Booking.final_amount

### 7.3 trg_LogBookingCancellation
**Type**: AFTER UPDATE on Booking
**Purpose**: Logs cancellation to audit table

**Logic**:
- Checks if status changed to Cancelled
- Inserts audit log with old/new values
- Records who cancelled and when

### 7.4 trg_UpdateVendorRating
**Type**: AFTER INSERT on Review
**Purpose**: Recalculates vendor average rating

**Logic**:
- Calculates average of all reviews for vendor
- Updates Vendor.rating

### 7.5 trg_AuditPaymentInsert
**Type**: AFTER INSERT on Payment
**Purpose**: Logs all payment transactions

---

## 8. Complex Queries

### 8.1 5-Table Join: Complete Event Details
```sql
SELECT 
    e.event_id,
    e.event_name,
    CONCAT(u.first_name, ' ', u.last_name) AS client_name,
    v.venue_name,
    b.booking_status,
    b.final_amount AS total_cost,
    COALESCE(SUM(p.amount), 0) AS amount_paid,
    COUNT(DISTINCT es.event_service_id) AS services_count,
    COUNT(DISTINCT est.staff_id) AS staff_assigned
FROM Event e
JOIN User u ON e.client_id = u.user_id
LEFT JOIN Venue v ON e.venue_id = v.venue_id
LEFT JOIN Booking b ON e.event_id = b.event_id
LEFT JOIN Payment p ON b.booking_id = p.booking_id AND p.status = 'Completed'
LEFT JOIN Event_Service es ON e.event_id = es.event_id
LEFT JOIN Event_Staff est ON e.event_id = est.event_id
WHERE e.deleted_at IS NULL
GROUP BY e.event_id
ORDER BY e.event_date;
```

### 8.2 Correlated Subquery: Client Spending Ranking
```sql
SELECT 
    u.user_id,
    CONCAT(u.first_name, ' ', u.last_name) AS client_name,
    SUM(b.final_amount) AS total_spent,
    (SELECT SUM(p.amount) 
     FROM Payment p 
     JOIN Booking b2 ON p.booking_id = b2.booking_id 
     JOIN Event e2 ON b2.event_id = e2.event_id 
     WHERE e2.client_id = u.user_id AND p.status = 'Completed') AS total_paid
FROM User u
JOIN Event e ON u.user_id = e.client_id
LEFT JOIN Booking b ON e.event_id = b.event_id
WHERE u.role = 'Client'
GROUP BY u.user_id
ORDER BY total_spent DESC;
```

### 8.3 Window Function: Monthly Booking Growth
```sql
SELECT 
    DATE_FORMAT(b.created_at, '%Y-%m') AS month,
    COUNT(b.booking_id) AS new_bookings,
    LAG(COUNT(b.booking_id)) OVER (ORDER BY DATE_FORMAT(b.created_at, '%Y-%m')) AS prev_month,
    COUNT(b.booking_id) - LAG(COUNT(b.booking_id)) OVER (ORDER BY DATE_FORMAT(b.created_at, '%Y-%m')) AS growth
FROM Booking b
GROUP BY DATE_FORMAT(b.created_at, '%Y-%m');
```

---

## 9. Indexing Strategy

### 9.1 Indexes Created

| Table | Index Name | Columns | Purpose |
|-------|------------|---------|---------|
| User | idx_user_email | email | Fast login lookup |
| User | idx_user_role | role | Role-based filtering |
| Venue | idx_venue_city | city | Location-based search |
| Venue | idx_venue_capacity | capacity | Capacity filtering |
| Event | idx_event_date | event_date | Date range queries |
| Event | idx_event_date_status | event_date, status | Common query pattern |
| Booking | idx_booking_status | booking_status | Status filtering |
| Booking | idx_booking_venue_date | venue_id, event_date | Double-booking check |
| Payment | idx_payment_date | payment_date | Revenue reports |
| Event_Service | idx_eventservice_service_status | service_id, status | Vendor performance |

### 9.2 Composite Indexes

```sql
-- For date range + status queries
CREATE INDEX idx_event_date_status ON Event(event_date, status);

-- For venue availability checks
CREATE INDEX idx_booking_venue_date_status ON Booking(venue_id, event_date, booking_status);

-- For revenue reports
CREATE INDEX idx_payment_date_status ON Payment(payment_date, status);
```

### 9.3 Full-Text Indexes
```sql
CREATE FULLTEXT INDEX idx_event_name_desc ON Event(event_name, description);
CREATE FULLTEXT INDEX idx_venue_name_desc ON Venue(venue_name, description);
```

### 9.4 Indexing Justification

| Query Pattern | Index Used | Performance Gain |
|---------------|------------|------------------|
| User login | idx_user_email | O(1) vs O(n) |
| Venue search by city | idx_venue_city | Reduces scan |
| Event calendar | idx_event_date | Range query optimization |
| Double booking check | idx_booking_venue_date | Fast conflict detection |
| Revenue reports | idx_payment_date | Date range optimization |

---

## 10. Reports & Analytics

### 10.1 Total Revenue Per Month
```sql
SELECT 
    DATE_FORMAT(p.payment_date, '%Y-%m') AS month,
    SUM(p.amount) AS total_revenue,
    COUNT(DISTINCT p.booking_id) AS bookings
FROM Payment p
WHERE p.status = 'Completed'
GROUP BY DATE_FORMAT(p.payment_date, '%Y-%m')
ORDER BY month;
```

### 10.2 Event Type Popularity
```sql
SELECT 
    event_type,
    COUNT(*) AS total_events,
    AVG(expected_guests) AS avg_guests,
    SUM(b.final_amount) AS total_revenue
FROM Event e
LEFT JOIN Booking b ON e.event_id = b.event_id
GROUP BY event_type
ORDER BY total_events DESC;
```

### 10.3 Vendor Performance Report
```sql
SELECT 
    v.vendor_name,
    COUNT(DISTINCT es.event_id) AS events_served,
    SUM(es.total_price) AS total_revenue,
    AVG(r.vendor_rating) AS avg_rating,
    ROUND(
        COUNT(DISTINCT CASE WHEN es.status = 'Delivered' THEN es.event_service_id END) * 100.0 / 
        COUNT(DISTINCT es.event_service_id), 2
    ) AS completion_rate
FROM Vendor v
LEFT JOIN Service s ON v.vendor_id = s.vendor_id
LEFT JOIN Event_Service es ON s.service_id = es.service_id
LEFT JOIN Review r ON v.vendor_id = r.vendor_id
GROUP BY v.vendor_id
ORDER BY total_revenue DESC;
```

### 10.4 Customer Retention Rate
```sql
SELECT 
    'One-time' AS customer_type,
    COUNT(DISTINCT u.user_id) AS count,
    ROUND(COUNT(DISTINCT u.user_id) * 100.0 / total_clients, 2) AS percentage
FROM User u
JOIN Event e ON u.user_id = e.client_id
CROSS JOIN (SELECT COUNT(DISTINCT client_id) AS total_clients FROM Event) t
LEFT JOIN Event e2 ON u.user_id = e2.client_id AND e2.event_id != e.event_id
WHERE u.role = 'Client' AND e2.event_id IS NULL

UNION ALL

SELECT 
    'Repeat' AS customer_type,
    COUNT(DISTINCT u.user_id) AS count,
    ROUND(COUNT(DISTINCT u.user_id) * 100.0 / total_clients, 2) AS percentage
FROM User u
JOIN Event e ON u.user_id = e.client_id
CROSS JOIN (SELECT COUNT(DISTINCT client_id) AS total_clients FROM Event) t
JOIN Event e2 ON u.user_id = e2.client_id AND e2.event_id != e.event_id
WHERE u.role = 'Client';
```

### 10.5 Peak Booking Season
```sql
SELECT 
    MONTHNAME(e.event_date) AS month,
    COUNT(e.event_id) AS total_events,
    SUM(b.final_amount) AS total_revenue,
    CASE 
        WHEN MONTH(e.event_date) IN (6, 7, 8) THEN 'Summer Peak'
        WHEN MONTH(e.event_date) IN (12, 1, 2) THEN 'Winter Peak'
        ELSE 'Shoulder Season'
    END AS season
FROM Event e
LEFT JOIN Booking b ON e.event_id = b.event_id
GROUP BY MONTH(e.event_date), MONTHNAME(e.event_date)
ORDER BY total_events DESC;
```

---

## 11. Advanced Features

### 11.1 Audit Logging System

**Table**: `Audit_Log`

**Features**:
- Tracks all INSERT, UPDATE, DELETE, CANCEL operations
- Stores old and new values as JSON
- Records who performed the action and when
- Includes IP address and user agent for security

**Usage**:
```sql
-- View all cancellations
SELECT * FROM Audit_Log 
WHERE action = 'CANCEL' 
ORDER BY performed_at DESC;

-- View changes to a specific booking
SELECT * FROM Audit_Log 
WHERE table_name = 'Booking' AND record_id = 1;
```

### 11.2 Soft Delete Implementation

**Implementation**: `deleted_at` timestamp column on major tables

**Benefits**:
- Preserves historical data
- Enables data recovery
- Maintains referential integrity

**Usage**:
```sql
-- Soft delete a user
UPDATE User SET deleted_at = NOW() WHERE user_id = 5;

-- Query only active users
SELECT * FROM User WHERE deleted_at IS NULL;

-- Include deleted users (for admin)
SELECT * FROM User;
```

### 11.3 Status Management

**Event Status Flow**:
```
Planning → Confirmed → In Progress → Completed
    ↓
Cancelled
```

**Booking Status Flow**:
```
Pending → Confirmed → Completed
    ↓
Cancelled
```

**Payment Status**:
```
Unpaid → Partial → Paid → Refunded
```

### 11.4 Transaction Handling

All stored procedures use transactions:
```sql
START TRANSACTION;
-- Operations...
IF error THEN
    ROLLBACK;
ELSE
    COMMIT;
END IF;
```

### 11.5 Role-Based Access Logic

**Roles**:
- **Admin**: Full access to all operations
- **Client**: Can create events, view own bookings, make payments
- **Staff**: Can be assigned to events, view assigned events

**Implementation**: Role-based filtering in application layer

---

## 12. Project Architecture

### 12.1 System Architecture

```
┌─────────────────────────────────────────────────────────────┐
│                    Application Layer                         │
│  (Web App / Mobile App / API)                               │
└───────────────────────┬─────────────────────────────────────┘
                        │ SQL Queries
┌───────────────────────▼─────────────────────────────────────┐
│                    Database Layer                            │
│  ┌─────────────┐  ┌─────────────┐  ┌─────────────┐         │
│  │   Schema    │  │  Stored     │  │  Triggers   │         │
│  │   Tables    │  │ Procedures  │  │             │         │
│  └─────────────┘  └─────────────┘  └─────────────┘         │
│  ┌─────────────┐  ┌─────────────┐  ┌─────────────┐         │
│  │   Views     │  │  Functions  │  │   Indexes   │         │
│  └─────────────┘  └─────────────┘  └─────────────┘         │
└─────────────────────────────────────────────────────────────┘
```

### 12.2 Database Layer Components

| Component | Count | Purpose |
|-----------|-------|---------|
| Tables | 13 | Data storage |
| Stored Procedures | 7 | Business logic |
| Triggers | 5 | Automated actions |
| Views | 3 | Simplified queries |
| Functions | 3 | Reusable calculations |
| Indexes | 25+ | Performance |

### 12.3 Data Flow

1. **Booking Creation Flow**:
   ```
   Client → sp_CreateEventBooking → Event + Booking + Venue_Availability
   ```

2. **Payment Flow**:
   ```
   Payment → sp_ProcessPayment → Payment + Booking Update + Audit_Log
   ```

3. **Service Addition Flow**:
   ```
   Service → sp_AssignServiceToEvent → Event_Service + Cost Recalculation
   ```

---

## 13. Limitations & Future Enhancements

### 13.1 Current Limitations

1. **No Multi-Currency Support**: All prices in single currency
2. **Limited Recurring Events**: No native support for recurring events
3. **No Inventory Management**: Equipment tracking not implemented
4. **Basic Notification System**: No email/SMS notification tables
5. **Single Location**: No multi-location venue support

### 13.2 Future Enhancements

| Feature | Description | Priority |
|---------|-------------|----------|
| Multi-Currency | Support for USD, EUR, GBP, etc. | High |
| Recurring Events | Weekly/monthly event templates | Medium |
| Inventory Management | Track equipment and supplies | Medium |
| Notification System | Email/SMS notification queue | High |
| Advanced Reporting | Power BI/Tableau integration | Medium |
| Mobile API | RESTful API for mobile apps | High |
| Calendar Integration | Google/Outlook calendar sync | Low |
| AI Recommendations | Venue/vendor recommendations | Low |
| Multi-Tenancy | Support multiple event companies | Medium |
| Document Management | Contract and invoice storage | Medium |

### 13.3 Scalability Considerations

- **Partitioning**: Consider partitioning Payment and Audit_Log by date
- **Sharding**: For multi-region deployment
- **Caching**: Implement Redis for frequently accessed data
- **Read Replicas**: For reporting queries

---

## 14. Quick Reference

### 14.1 Common Queries

```sql
-- Get all active events
SELECT * FROM vw_ActiveEvents;

-- Get monthly revenue
SELECT * FROM vw_RevenueSummary;

-- Get vendor performance
SELECT * FROM vw_VendorPerformance;

-- Check venue availability
SELECT fn_IsVenueAvailable(1, '2024-12-25');

-- Calculate event cost
SELECT fn_CalculateEventTotal(1);
```

### 14.2 Sample Procedure Calls

```sql
-- Create new booking
CALL sp_CreateEventBooking(
    3, 1, 'Test Event', 'Wedding', 'Description',
    '2024-12-25', '18:00:00', '23:00:00',
    100, 20000.00, 'None',
    @event_id, @booking_id, @success, @message
);
SELECT @event_id, @booking_id, @success, @message;

-- Cancel booking
CALL sp_CancelBooking(1, 1, 'Client request', @success, @message);
SELECT @success, @message;

-- Get revenue report
CALL sp_GetMonthlyRevenueReport('2024-01-01', '2024-12-31');
```

---

## 15. Conclusion

This Event Planner Database System provides a comprehensive, industry-level solution for event management. Key strengths include:

- **3NF Normalization**: Clean, efficient schema design
- **Complete CRUD Operations**: Full lifecycle management
- **Business Logic**: Stored procedures for complex operations
- **Data Integrity**: Triggers and constraints ensure consistency
- **Audit Trail**: Complete change tracking
- **Analytics Ready**: Complex queries for reporting
- **Scalable Design**: Ready for growth and enhancements

The system is suitable for:
- Portfolio projects
- Database design interviews
- Academic submissions
- Professional event management platforms

---

**Document Version**: 1.0  
**Last Updated**: 2024  
**Author**: Database Design Portfolio Project
