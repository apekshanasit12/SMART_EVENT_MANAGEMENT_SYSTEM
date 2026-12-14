
# Smart Event Management System. 📊

A beginner-level SQL project that manages events, venues, organizers, attendees, ticket bookings and payments.

**Database:** MySQL 8.0 or newer

## How to run

**MySQL Workbench:** open `event_management.sql` and click the lightning icon to run the whole script.

**Command line:**

```bash
mysql -u root -p < event_management.sql
```

> The script drops any existing database named `event_management` before creating it again.

## Database schema

```mermaid
erDiagram
    VENUES     ||--o{ EVENTS   : hosts
    ORGANIZERS ||--o{ EVENTS   : manages
    EVENTS     ||--o{ TICKETS  : has
    ATTENDEES  ||--o{ TICKETS  : books
    TICKETS    ||--o{ PAYMENTS : "paid by"
```

`PK` = Primary Key, `FK` = Foreign Key

| Table | Columns |
|---|---|
| `venues` | `venue_id` (PK), `venue_name`, `location`, `capacity` |
| `organizers` | `organizer_id` (PK), `organizer_name`, `contact_email`, `phone_number` |
| `attendees` | `attendee_id` (PK), `name`, `email`, `phone_number` |
| `events` | `event_id` (PK), `event_name`, `event_date`, `venue_id` (FK), `organizer_id` (FK), `ticket_price`, `total_seats`, `available_seats` |
| `tickets` | `ticket_id` (PK), `event_id` (FK), `attendee_id` (FK), `booking_date`, `status` |
| `payments` | `payment_id` (PK), `ticket_id` (FK), `amount_paid`, `payment_status`, `payment_date` |

There is also a view, `event_revenue`, which stores the revenue query so that it can be reused.

## Explanation

- One venue can host many events, and one organizer can manage many events.
- A ticket connects one attendee to one event.
- A payment always belongs to a ticket.

### Rules

| Rule | How it is enforced |
|---|---|
| No duplicate bookings | `UNIQUE (event_id, attendee_id)` on `tickets` |
| No payment without a ticket | Foreign key `payments.ticket_id` |
| No negative seats or prices | `CHECK` constraints |
| Only valid statuses | `ENUM` columns |

### Design choices

- **Revenue** is the sum of `Success` payments on tickets that are not cancelled.
- **Attendee count** ignores cancelled tickets. `Pending` tickets hold a seat.
- **Cancelled bookings:** the row is kept, so the same attendee cannot create a second ticket for that event. Update the old ticket's status to book again.
- **Seats** are recalculated after the sample data is loaded. Later bookings must update `available_seats`, as shown in the CRUD section (no triggers are used).
- **FULL OUTER JOIN** is not available in MySQL, so it is built with `LEFT JOIN`, `UNION` and `RIGHT JOIN`.

## Queries included

| # | Topic | What it shows |
|---|---|---|
| 1 | CRUD | Add, search, update and delete records in the main tables |
| 2 | WHERE, HAVING, LIMIT | Upcoming events by city, top 5 by revenue, bookings in the last 7 days |
| 3 | AND, OR, NOT | December events with free seats, booked or pending attendees, events not full |
| 4 | ORDER BY, GROUP BY | Events by date, attendees and revenue per event |
| 5 | Aggregates | Total revenue, most attended event, average ticket price |
| 6 | Keys | Payments linked to tickets, refunds due, constraint tests |
| 7 | Joins | INNER, LEFT, RIGHT and FULL OUTER (emulated) |
| 8 | Subqueries | Above-average revenue, repeat attendees, busy organizers |
| 9 | Date functions | Monthly trend, days remaining, date formatting |
| 10 | String functions | `UPPER`, `TRIM`, `COALESCE` |
| 11 | Window functions | Revenue rank, cumulative sales, running attendee total |
| 12 | CASE | Demand category, payment status labels |

## Note on sample data

All data is made up. Some booking and payment dates are set relative to today, so the "last 7 days" query keeps returning results. Event dates are fixed (October 2026 to April 2027), so "upcoming event" queries will return fewer rows as time passes.
