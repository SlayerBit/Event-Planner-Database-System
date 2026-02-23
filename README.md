# Event Planner Database System

## Overview

A fully normalized (3NF) relational database system designed for
managing end-to-end event planning operations. This project demonstrates
advanced SQL concepts including stored procedures, triggers, views,
functions, indexing strategies, and analytical queries.

## Key Features

-   13 relational tables (3NF normalized)
-   7 Stored Procedures (transaction-safe business logic)
-   5 Triggers (automation & data integrity)
-   3 Views for reporting
-   3 SQL Functions for reusable calculations
-   Audit logging system with JSON tracking
-   Double booking prevention logic
-   Revenue and analytics queries (window functions, subqueries)
-   Composite and full-text indexing

## Technologies Used

-   MySQL
-   InnoDB Engine
-   UTF8MB4 Character Set

## Database Components

  Component           Count
  ------------------- -------
  Tables              13
  Stored Procedures   7
  Triggers            5
  Views               3
  Functions           3
  Indexes             25+

## Core Modules

-   User Management (Admin, Client, Staff)
-   Event Lifecycle Management
-   Venue & Availability Tracking
-   Vendor & Service Catalog
-   Booking & Payment Processing
-   Staff Assignment & Cost Tracking
-   Review & Rating System
-   Revenue & Business Analytics

## How to Run

1.  Create a MySQL database.

2.  Import the schema file:

    mysql -u username -p \< schema.sql

3.  Execute sample procedure:

    CALL sp_GetMonthlyRevenueReport('2024-01-01','2024-12-31');

## Architecture

Application Layer ↓ Stored Procedures & Triggers ↓ Relational Schema
(3NF) ↓ Indexes & Views (Performance & Reporting)

## Highlights

-   Transaction-safe booking system
-   Automatic cost recalculation
-   Vendor rating auto-update trigger
-   Audit trail for compliance
-   Window-function based analytics
-   Scalable schema design

## Suitable For

-   Database portfolio projects
-   Backend system design interviews
-   Academic submissions
-   Real-world event management systems

------------------------------------------------------------------------

Author: Database Portfolio Project
