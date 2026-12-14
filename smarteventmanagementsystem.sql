-- =====================================================================
--  SMART EVENT MANAGEMENT SYSTEM
--  Database : MySQL 8.0 or newer (needed for window functions)
--  Run the whole file from top to bottom.
-- =====================================================================
DROP DATABASE IF EXISTS event_management;
CREATE DATABASE event_management;
USE event_management;

-- MySQL Workbench blocks some UPDATEs by default. Turn that off here.
SET SQL_SAFE_UPDATES = 0;


-- =====================================================================
--  PART A: TABLES (Primary Keys and Foreign Keys)
-- =====================================================================

CREATE TABLE venues (
    venue_id    INT AUTO_INCREMENT PRIMARY KEY,
    venue_name  VARCHAR(100) NOT NULL,
    location    VARCHAR(100) NOT NULL,          -- city
    capacity    INT NOT NULL CHECK (capacity > 0)
);

CREATE TABLE organizers (
    organizer_id    INT AUTO_INCREMENT PRIMARY KEY,
    organizer_name  VARCHAR(100) NOT NULL,
    contact_email   VARCHAR(100),
    phone_number    VARCHAR(15)
);

CREATE TABLE attendees (
    attendee_id   INT AUTO_INCREMENT PRIMARY KEY,
    name          VARCHAR(100) NOT NULL,
    email         VARCHAR(100) UNIQUE,          -- can be NULL
    phone_number  VARCHAR(15)
);

CREATE TABLE events (
    event_id         INT AUTO_INCREMENT PRIMARY KEY,
    event_name       VARCHAR(100) NOT NULL,
    event_date       DATE NOT NULL,
    venue_id         INT NOT NULL,
    organizer_id     INT NOT NULL,
    ticket_price     DECIMAL(10,2) NOT NULL CHECK (ticket_price >= 0),
    total_seats      INT NOT NULL CHECK (total_seats > 0),
    available_seats  INT NOT NULL CHECK (available_seats >= 0),
    FOREIGN KEY (venue_id)     REFERENCES venues(venue_id),
    FOREIGN KEY (organizer_id) REFERENCES organizers(organizer_id)
);

CREATE TABLE tickets (
    ticket_id     INT AUTO_INCREMENT PRIMARY KEY,
    event_id      INT NOT NULL,
    attendee_id   INT NOT NULL,
    booking_date  DATE NOT NULL,
    status        ENUM('Confirmed','Cancelled','Pending') NOT NULL DEFAULT 'Pending',
    FOREIGN KEY (event_id)    REFERENCES events(event_id),
    FOREIGN KEY (attendee_id) REFERENCES attendees(attendee_id),
    -- An attendee cannot book the same event twice
    UNIQUE (event_id, attendee_id)
);

CREATE TABLE payments (
    payment_id      INT AUTO_INCREMENT PRIMARY KEY,
    ticket_id       INT NOT NULL,
    amount_paid     DECIMAL(10,2) NOT NULL CHECK (amount_paid >= 0),
    payment_status  ENUM('Success','Failed','Pending') NOT NULL DEFAULT 'Pending',
    payment_date    DATETIME NOT NULL,
    -- Every payment must belong to a real ticket
    FOREIGN KEY (ticket_id) REFERENCES tickets(ticket_id) ON DELETE CASCADE
);


-- =====================================================================
--  PART B: SAMPLE DATA
-- =====================================================================

INSERT INTO venues (venue_name, location, capacity) VALUES
('City Convention Hall', 'Ahmedabad', 500),
('Riverside Auditorium', 'Surat',     300),
('Tech Park Arena',      'Mumbai',    800),
('Green Garden Lawn',    'Surat',     200);

INSERT INTO organizers (organizer_name, contact_email, phone_number) VALUES
('Bright Events',  'hello@brightevents.example', '9000000001'),
('TechTalks Club', 'team@techtalks.example',     '9000000002'),
('Melody Makers',  'info@melody.example',        '9000000003');

INSERT INTO attendees (name, email, phone_number) VALUES
('  Aarav Shah  ', 'aarav@example.com', '9100000001'),
('Diya Patel',     'diya@example.com',  '9100000002'),
('  Kabir Mehta',  NULL,                '9100000003'),
('Isha Desai  ',   'isha@example.com',  '9100000004'),
('Rohan Joshi',    'rohan@example.com', '9100000005'),
('Meera Nair',     NULL,                '9100000006'),
('Vivaan Rao',     'vivaan@example.com','9100000007'),
('Anaya Iyer',     'anaya@example.com', '9100000008'),
('Neel Trivedi',   'neel@example.com',  '9100000009'),
('Sara Khan',      'sara@example.com',  '9100000010');

-- available_seats starts equal to total_seats; it is recalculated below.
INSERT INTO events
(event_name, event_date, venue_id, organizer_id, ticket_price, total_seats, available_seats) VALUES
('Startup Summit',      '2026-10-10', 1, 1, 1500.00, 10, 10),
('Python Workshop',     '2026-11-15', 2, 2,  500.00,  5,  5),
('Winter Music Fest',   '2026-12-20', 4, 3, 1200.00, 10, 10),
('AI Conference',       '2026-12-28', 3, 2, 2000.00, 20, 20),
('New Year Gala',       '2026-12-31', 1, 1, 2500.00,  5,  5),
('Data Science Meetup', '2027-01-18', 2, 2,  300.00, 10, 10),
('Food Carnival',       '2027-02-07', 4, 1,  200.00, 50, 50),
('Business Expo',       '2027-03-12', 3, 1,  800.00,100,100),
('Poetry Evening',      '2027-04-05', 2, 3,  250.00, 30, 30);

-- Bookings for past events use fixed dates. Recent bookings use
-- CURDATE() so that the "last 7 days" query always returns rows.
INSERT INTO tickets (event_id, attendee_id, booking_date, status) VALUES
(1, 1, '2026-09-20',                  'Confirmed'),   -- ticket 1
(1, 2, '2026-09-22',                  'Confirmed'),   -- 2
(1, 4, '2026-09-25',                  'Cancelled'),   -- 3
(2, 1, '2026-11-01',                  'Confirmed'),   -- 4
(2, 2, '2026-11-02',                  'Confirmed'),   -- 5
(2, 3, '2026-11-03',                  'Confirmed'),   -- 6
(2, 4, '2026-11-04',                  'Confirmed'),   -- 7
(2, 5, '2026-11-05',                  'Confirmed'),   -- 8
(3, 1, CURDATE() - INTERVAL 20 DAY,   'Confirmed'),   -- 9
(3, 2, CURDATE() - INTERVAL 15 DAY,   'Confirmed'),   -- 10
(3, 3, CURDATE() - INTERVAL 12 DAY,   'Confirmed'),   -- 11
(3, 4, CURDATE() - INTERVAL 10 DAY,   'Confirmed'),   -- 12
(3, 5, CURDATE() - INTERVAL 6 DAY,    'Confirmed'),   -- 13
(3, 6, CURDATE() - INTERVAL 3 DAY,    'Pending'),     -- 14
(3, 7, CURDATE() - INTERVAL 1 DAY,    'Pending'),     -- 15
(4, 1, CURDATE() - INTERVAL 9 DAY,    'Confirmed'),   -- 16
(4, 8, CURDATE() - INTERVAL 2 DAY,    'Confirmed'),   -- 17
(5, 2, CURDATE() - INTERVAL 8 DAY,    'Confirmed'),   -- 18
(5, 5, CURDATE() - INTERVAL 5 DAY,    'Confirmed'),   -- 19
(5, 6, CURDATE() - INTERVAL 4 DAY,    'Confirmed'),   -- 20
(5, 7, CURDATE() - INTERVAL 2 DAY,    'Confirmed'),   -- 21
(5, 8, CURDATE() - INTERVAL 1 DAY,    'Confirmed'),   -- 22
(6, 3, CURDATE(),                     'Pending'),     -- 23
(7, 4, CURDATE() - INTERVAL 1 DAY,    'Confirmed');   -- 24

INSERT INTO payments (ticket_id, amount_paid, payment_status, payment_date) VALUES
( 1, 1500.00, 'Success', '2026-09-20 10:15:00'),
( 2, 1500.00, 'Success', '2026-09-22 11:30:00'),
( 3, 1500.00, 'Success', '2026-09-25 09:00:00'),   -- cancelled: refund due
( 4,  500.00, 'Success', '2026-11-01 14:00:00'),
( 5,  500.00, 'Success', '2026-11-02 15:10:00'),
( 6,  500.00, 'Success', '2026-11-03 16:20:00'),
( 7,  500.00, 'Success', '2026-11-04 17:30:00'),
( 8,  500.00, 'Success', '2026-11-05 18:40:00'),
( 9, 1200.00, 'Success', NOW() - INTERVAL 20 DAY),
(10, 1200.00, 'Success', NOW() - INTERVAL 15 DAY),
(11, 1200.00, 'Success', NOW() - INTERVAL 12 DAY),
(12, 1200.00, 'Success', NOW() - INTERVAL 10 DAY),
(13, 1200.00, 'Success', NOW() - INTERVAL 6 DAY),
(14, 1200.00, 'Pending', NOW() - INTERVAL 3 DAY),
(15, 1200.00, 'Failed',  NOW() - INTERVAL 1 DAY),
(16, 2000.00, 'Success', NOW() - INTERVAL 9 DAY),
(17, 2000.00, 'Success', NOW() - INTERVAL 2 DAY),
(18, 2500.00, 'Success', NOW() - INTERVAL 8 DAY),
(19, 2500.00, 'Success', NOW() - INTERVAL 5 DAY),
(20, 2500.00, 'Success', NOW() - INTERVAL 4 DAY),
(21, 2500.00, 'Success', NOW() - INTERVAL 2 DAY),
(22, 2500.00, 'Success', NOW() - INTERVAL 1 DAY),
(23,  300.00, 'Pending', NOW()),
(24,  200.00, 'Success', NOW() - INTERVAL 1 DAY);

-- Seats left = total seats - tickets that are not cancelled
UPDATE events e
SET available_seats = total_seats - (
    SELECT COUNT(*) FROM tickets t
    WHERE t.event_id = e.event_id AND t.status <> 'Cancelled'
);

-- A VIEW is a saved query. We reuse it in several reports.
-- Revenue counts only successful payments on tickets that are not cancelled.
CREATE VIEW event_revenue AS
SELECT e.event_id,
       e.event_name,
       COALESCE(SUM(p.amount_paid), 0) AS revenue
FROM events e
LEFT JOIN tickets t  ON t.event_id = e.event_id AND t.status <> 'Cancelled'
LEFT JOIN payments p ON p.ticket_id = t.ticket_id AND p.payment_status = 'Success'
GROUP BY e.event_id, e.event_name;


-- =====================================================================
--  1. CRUD OPERATIONS
--  New practice rows are created, changed and deleted, so the sample
--  data above stays the same for the reports.
-- =====================================================================

-- ---------- CREATE (add) ----------
INSERT INTO venues (venue_name, location, capacity)
VALUES ('Demo Hall', 'Vadodara', 100);
SET @venue_id = LAST_INSERT_ID();          -- remember the new id

INSERT INTO organizers (organizer_name, contact_email, phone_number)
VALUES ('Demo Organizer', 'demo@example.com', '9000000099');
SET @organizer_id = LAST_INSERT_ID();

INSERT INTO events
(event_name, event_date, venue_id, organizer_id, ticket_price, total_seats, available_seats)
VALUES ('Demo Event', '2027-05-01', @venue_id, @organizer_id, 100.00, 50, 50);
SET @event_id = LAST_INSERT_ID();

INSERT INTO attendees (name, email, phone_number)
VALUES ('Demo Person', 'person@example.com', '9100000099');
SET @attendee_id = LAST_INSERT_ID();

-- Book a ticket. A transaction keeps both changes together.
START TRANSACTION;
INSERT INTO tickets (event_id, attendee_id, booking_date, status)
VALUES (@event_id, @attendee_id, CURDATE(), 'Confirmed');
SET @ticket_id = LAST_INSERT_ID();
UPDATE events SET available_seats = available_seats - 1 WHERE event_id = @event_id;
COMMIT;

-- ---------- READ (search) ----------
SELECT * FROM venues     WHERE location = 'Vadodara';
SELECT * FROM organizers WHERE organizer_name LIKE 'Demo%';
SELECT * FROM events     WHERE event_name LIKE '%Demo%';
SELECT * FROM attendees  WHERE email = 'person@example.com';
SELECT * FROM tickets    WHERE ticket_id = @ticket_id;

-- ---------- UPDATE (modify) ----------
UPDATE venues     SET capacity = 120              WHERE venue_id = @venue_id;
UPDATE organizers SET phone_number = '9000000088' WHERE organizer_id = @organizer_id;
UPDATE events     SET ticket_price = 150.00       WHERE event_id = @event_id;
UPDATE attendees  SET phone_number = '9100000088' WHERE attendee_id = @attendee_id;

-- Cancel the ticket and give the seat back
START TRANSACTION;
UPDATE tickets SET status = 'Cancelled' WHERE ticket_id = @ticket_id;
UPDATE events SET available_seats = available_seats + 1 WHERE event_id = @event_id;
COMMIT;

-- ---------- DELETE ----------
-- Delete child rows first, because of the foreign keys
DELETE FROM tickets    WHERE ticket_id = @ticket_id;
DELETE FROM events     WHERE event_id = @event_id;
DELETE FROM attendees  WHERE attendee_id = @attendee_id;
DELETE FROM organizers WHERE organizer_id = @organizer_id;
DELETE FROM venues     WHERE venue_id = @venue_id;


-- =====================================================================
--  2. SQL CLAUSES (WHERE, HAVING, LIMIT)
-- =====================================================================

-- 2.1 Upcoming events in a specific city
SELECT e.event_name, e.event_date, v.venue_name, v.location
FROM events e
JOIN venues v ON v.venue_id = e.venue_id
WHERE v.location = 'Surat' AND e.event_date >= CURDATE()
ORDER BY e.event_date;

-- 2.2 Top 5 highest revenue-generating events
SELECT event_name, revenue
FROM event_revenue
ORDER BY revenue DESC
LIMIT 5;

-- 2.3 Attendees who booked tickets in the last 7 days
SELECT DISTINCT a.attendee_id, TRIM(a.name) AS name
FROM attendees a
JOIN tickets t ON t.attendee_id = a.attendee_id
WHERE t.booking_date >= CURDATE() - INTERVAL 7 DAY;

-- 2.4 HAVING example: events that have at least 3 active bookings
SELECT event_id, COUNT(*) AS bookings
FROM tickets
WHERE status <> 'Cancelled'
GROUP BY event_id
HAVING COUNT(*) >= 3;


-- =====================================================================
--  3. SQL OPERATORS (AND, OR, NOT)
-- =====================================================================

-- 3.1 December events AND more than 50% seats available
SELECT event_name, event_date, available_seats, total_seats
FROM events
WHERE MONTH(event_date) = 12
  AND available_seats > total_seats * 0.5;

-- 3.2 Attendees who have booked a ticket OR have a pending payment
SELECT DISTINCT a.attendee_id, TRIM(a.name) AS name
FROM attendees a
LEFT JOIN tickets t  ON t.attendee_id = a.attendee_id
LEFT JOIN payments p ON p.ticket_id = t.ticket_id
WHERE t.status = 'Confirmed' OR p.payment_status = 'Pending';

-- 3.3 Events that are NOT fully booked
SELECT event_name, available_seats
FROM events
WHERE NOT available_seats = 0;


-- =====================================================================
--  4. SORTING AND GROUPING (ORDER BY, GROUP BY)
-- =====================================================================

-- 4.1 Events sorted by date (ascending)
SELECT event_name, event_date
FROM events
ORDER BY event_date ASC;

-- 4.2 Number of attendees per event (cancelled tickets not counted)
SELECT e.event_name, COUNT(t.ticket_id) AS attendee_count
FROM events e
LEFT JOIN tickets t ON t.event_id = e.event_id AND t.status <> 'Cancelled'
GROUP BY e.event_id, e.event_name
ORDER BY attendee_count DESC;

-- 4.3 Total revenue per event
SELECT event_name, revenue
FROM event_revenue
ORDER BY revenue DESC;


-- =====================================================================
--  5. AGGREGATE FUNCTIONS (SUM, AVG, MAX, MIN, COUNT)
-- =====================================================================

-- 5.1 Total revenue from all events
SELECT SUM(revenue) AS total_revenue FROM event_revenue;

-- 5.2 Event with the highest number of attendees
SELECT e.event_name, COUNT(*) AS attendee_count
FROM events e
JOIN tickets t ON t.event_id = e.event_id
WHERE t.status <> 'Cancelled'
GROUP BY e.event_id, e.event_name
ORDER BY attendee_count DESC
LIMIT 1;

-- 5.3 Average, highest and lowest ticket price
SELECT ROUND(AVG(ticket_price), 2) AS average_price,
       MAX(ticket_price)           AS highest_price,
       MIN(ticket_price)           AS lowest_price
FROM events;


-- =====================================================================
--  6. PRIMARY AND FOREIGN KEY RELATIONSHIPS
--  The rules are defined in PART A. These queries show them working.
-- =====================================================================

-- 6.1 Payments linked to their tickets, events and attendees
SELECT p.payment_id, t.ticket_id, e.event_name, TRIM(a.name) AS name,
       p.amount_paid, p.payment_status
FROM payments p
JOIN tickets t   ON t.ticket_id = p.ticket_id
JOIN events e    ON e.event_id = t.event_id
JOIN attendees a ON a.attendee_id = t.attendee_id
ORDER BY p.payment_id;

-- 6.2 Refunds due: money was paid but the ticket was cancelled
SELECT p.payment_id, p.ticket_id, p.amount_paid AS refund_amount
FROM payments p
JOIN tickets t ON t.ticket_id = p.ticket_id
WHERE t.status = 'Cancelled' AND p.payment_status = 'Success';

-- 6.3 Tests that SHOULD FAIL. Remove the "--" and run one at a time.
-- Duplicate booking (attendee 1 already has a ticket for event 1):
-- INSERT INTO tickets (event_id, attendee_id, booking_date) VALUES (1, 1, CURDATE());
-- Payment for a ticket that does not exist:
-- INSERT INTO payments (ticket_id, amount_paid, payment_date) VALUES (999, 100, NOW());


-- =====================================================================
--  7. JOINS
-- =====================================================================

-- 7.1 INNER JOIN: event details with venue information
SELECT e.event_name, e.event_date, v.venue_name, v.location, v.capacity
FROM events e
INNER JOIN venues v ON v.venue_id = e.venue_id;

-- 7.2 LEFT JOIN: booked a ticket but did not complete payment
SELECT TRIM(a.name) AS name, t.ticket_id, p.payment_status
FROM tickets t
INNER JOIN attendees a ON a.attendee_id = t.attendee_id
LEFT JOIN payments p   ON p.ticket_id = t.ticket_id AND p.payment_status = 'Success'
WHERE p.payment_id IS NULL AND t.status <> 'Cancelled';

-- 7.3 RIGHT JOIN: events without any attendees
SELECT e.event_name
FROM tickets t
RIGHT JOIN events e ON e.event_id = t.event_id AND t.status <> 'Cancelled'
WHERE t.ticket_id IS NULL;

-- 7.4 FULL OUTER JOIN: attendees who have not booked any ticket
-- MySQL has no FULL OUTER JOIN, so we combine LEFT and RIGHT JOIN with UNION.
SELECT attendee_id, name
FROM (
    SELECT a.attendee_id, TRIM(a.name) AS name, t.ticket_id
    FROM attendees a
    LEFT JOIN tickets t ON t.attendee_id = a.attendee_id
    UNION
    SELECT a.attendee_id, TRIM(a.name) AS name, t.ticket_id
    FROM attendees a
    RIGHT JOIN tickets t ON t.attendee_id = a.attendee_id
) AS full_join
WHERE ticket_id IS NULL;


-- =====================================================================
--  8. SUBQUERIES
-- =====================================================================

-- 8.1 Events with revenue above the average revenue per event
SELECT event_name, revenue
FROM event_revenue
WHERE revenue > (SELECT AVG(revenue) FROM event_revenue);

-- 8.2 Attendees who booked tickets for multiple events
SELECT attendee_id, TRIM(name) AS name
FROM attendees
WHERE attendee_id IN (
    SELECT attendee_id
    FROM tickets
    WHERE status <> 'Cancelled'
    GROUP BY attendee_id
    HAVING COUNT(DISTINCT event_id) > 1
);

-- 8.3 Organizers who have managed more than 3 events
SELECT organizer_name
FROM organizers
WHERE organizer_id IN (
    SELECT organizer_id
    FROM events
    GROUP BY organizer_id
    HAVING COUNT(*) > 3
);


-- =====================================================================
--  9. DATE AND TIME FUNCTIONS
-- =====================================================================

-- 9.1 Month-wise event trend
SELECT YEAR(event_date)      AS event_year,
       MONTH(event_date)     AS month_number,
       MONTHNAME(event_date) AS month_name,
       COUNT(*)              AS event_count
FROM events
GROUP BY YEAR(event_date), MONTH(event_date), MONTHNAME(event_date)
ORDER BY event_year, month_number;

-- 9.2 Days remaining for upcoming events
SELECT event_name, event_date, DATEDIFF(event_date, CURDATE()) AS days_remaining
FROM events
WHERE event_date >= CURDATE()
ORDER BY event_date;

-- 9.3 Payment date as YYYY-MM-DD HH:MM:SS
SELECT payment_id,
       DATE_FORMAT(payment_date, '%Y-%m-%d %H:%i:%s') AS formatted_date
FROM payments;


-- =====================================================================
--  10. STRING FUNCTIONS
-- =====================================================================

-- 10.1 Organizer names in uppercase
SELECT UPPER(organizer_name) AS organizer_name FROM organizers;

-- 10.2 Remove extra spaces at the start and end of attendee names
UPDATE attendees SET name = TRIM(name);
SELECT attendee_id, name FROM attendees;

-- 10.3 Show "Not Provided" in place of NULL emails
SELECT name, COALESCE(email, 'Not Provided') AS email
FROM attendees;


-- =====================================================================
--  11. WINDOW FUNCTIONS
-- =====================================================================

-- 11.1 Rank events by total revenue
SELECT event_name, revenue,
       RANK() OVER (ORDER BY revenue DESC) AS revenue_rank
FROM event_revenue;

-- 11.2 Cumulative sum of ticket sales over time
SELECT p.payment_id, p.payment_date, p.amount_paid,
       SUM(p.amount_paid) OVER (ORDER BY p.payment_date, p.payment_id)
           AS cumulative_sales
FROM payments p
JOIN tickets t ON t.ticket_id = p.ticket_id
WHERE p.payment_status = 'Success' AND t.status <> 'Cancelled'
ORDER BY p.payment_date, p.payment_id;

-- 11.3 Running total of attendees registered for each event
SELECT e.event_name, t.booking_date, t.attendee_id,
       COUNT(*) OVER (PARTITION BY t.event_id
                      ORDER BY t.booking_date, t.ticket_id) AS running_total
FROM tickets t
JOIN events e ON e.event_id = t.event_id
WHERE t.status <> 'Cancelled'
ORDER BY t.event_id, t.booking_date, t.ticket_id;


-- =====================================================================
--  12. CASE EXPRESSIONS
-- =====================================================================


SELECT event_name, available_seats, total_seats,
       CASE
           WHEN available_seats < total_seats * 0.20  THEN 'High Demand'
           WHEN available_seats <= total_seats * 0.50 THEN 'Moderate Demand'
           ELSE 'Low Demand'
       END AS demand_category
FROM events;

SELECT payment_id, ticket_id,
       CASE
           WHEN payment_status = 'Success' THEN 'Successful'
           WHEN payment_status = 'Failed'  THEN 'Failed'
           ELSE 'Pending'
       END AS payment_label
FROM payments;