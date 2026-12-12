# Sales Pipeline & Outreach Database (SQL)

A relational database for a B2B sales team that runs email and LinkedIn outreach campaigns. It tracks target companies, their contacts, every message sent, whether it was opened or replied to, and the deals that came out of those replies.

The project answers real sales questions with SQL: which campaign gets the most replies, which seniority level responds best, how long it takes to turn a first message into a deal, and how revenue builds up over time.

**Database:** PostgreSQL 14+  
**Concepts used:** normalised schema design, primary and foreign keys, CHECK and UNIQUE constraints, indexes, a view, INNER and LEFT JOINs, GROUP BY / HAVING, subqueries, NOT EXISTS, CTEs, window functions (`RANK`, `ROW_NUMBER`, running `SUM`), conditional aggregation and date functions.

## Files

| File | What it contains |
|---|---|
| `schema.sql` | Table definitions, constraints, indexes and the `v_campaign_performance` view |
| `data.sql` | Sample data: 8 companies, 15 contacts, 3 campaigns, 30 messages, 10 deals (all fictional) |
| `queries.sql` | 16 business questions answered with SQL |

## Schema

```mermaid
erDiagram
    companies ||--o{ contacts : employs
    contacts  ||--o{ outreach : receives
    campaigns ||--o{ outreach : sends
    contacts  ||--o{ deals    : opens
    campaigns |o--o{ deals    : sources

    companies { int company_id PK
                varchar name
                varchar industry
                varchar country
                int employee_count }
    contacts  { int contact_id PK
                int company_id FK
                varchar email UK
                varchar job_title
                varchar seniority }
    campaigns { int campaign_id PK
                varchar name
                varchar channel
                date start_date
                date end_date }
    outreach  { int outreach_id PK
                int campaign_id FK
                int contact_id FK
                smallint step_number
                timestamp sent_at
                bool opened
                bool replied }
    deals     { int deal_id PK
                int contact_id FK
                int campaign_id FK
                varchar stage
                numeric amount_inr
                date created_at
                date closed_at }
```

### Design decisions

- **One row per message in `outreach`.** A campaign sends a sequence of follow-ups, so a `UNIQUE (campaign_id, contact_id, step_number)` constraint stops the same step from being logged twice.
- **Business rules are constraints in the database, not left to the application.** `seniority`, `channel` and `stage` only accept known values. A deal must have a `closed_at` date if and only if it is `won` or `lost`, and it cannot close before it was created.
- **`deals.campaign_id` can be NULL**, so inbound deals that did not come from a campaign still fit the model.
- **Indexes on foreign keys** that are used in most joins.
- **A view (`v_campaign_performance`)** keeps the reply-rate calculation in one place so reports reuse it instead of repeating it.

## How to run

```bash
createdb sales_pipeline
psql -d sales_pipeline -f schema.sql
psql -d sales_pipeline -f data.sql
psql -d sales_pipeline -f queries.sql
```

## Questions answered

| # | Question | Technique |
|---|---|---|
| 1 | List contacts with their company and industry | INNER JOIN |
| 2 | Companies with no contacts yet | LEFT JOIN + IS NULL |
| 3 | Contacts never reached by any campaign | NOT EXISTS |
| 4 | Open rate and reply rate per campaign | Conditional aggregation |
| 5 | Campaigns where at least half the contacts replied | View |
| 6 | Reply rate by seniority level | GROUP BY + HAVING |
| 7 | Contacts reached in more than one campaign | COUNT DISTINCT + HAVING |
| 8 | Won revenue by industry | 3-table JOIN |
| 9 | Deals larger than the average deal | Scalar subquery |
| 10 | Sales funnel in pipeline order | CASE in ORDER BY |
| 11 | Rank deals by size inside each campaign | `RANK() OVER (PARTITION BY …)` |
| 12 | Running total of won revenue | `SUM() OVER (ORDER BY …)` |
| 13 | Days from first message to deal | CTE + date arithmetic |
| 14 | Which follow-up step gets replies | GROUP BY |
| 15 | Latest message sent to each contact | `ROW_NUMBER()` top-1 per group |
| 16 | Monthly outreach volume | `DATE_TRUNC` |

## Sample results

**Q4 – Campaign performance**

```sql
SELECT  c.name AS campaign, c.channel, COUNT(*) AS messages_sent,
        ROUND(100.0 * SUM(CASE WHEN o.opened  THEN 1 ELSE 0 END) / COUNT(*), 1) AS open_rate_pct,
        ROUND(100.0 * SUM(CASE WHEN o.replied THEN 1 ELSE 0 END) / COUNT(*), 1) AS reply_rate_pct
FROM    campaigns c
JOIN    outreach  o ON o.campaign_id = c.campaign_id
GROUP BY c.campaign_id, c.name, c.channel
ORDER BY reply_rate_pct DESC;
```

```
        campaign         | channel  | messages_sent | open_rate_pct | reply_rate_pct
-------------------------+----------+---------------+---------------+----------------
 Q3 LinkedIn Founders    | linkedin |             7 |          71.4 |           42.9
 Q3 Procurement Outreach | email    |            14 |          57.1 |           28.6
 Q4 Finance Leaders      | email    |             9 |          66.7 |           22.2
```

**Q6 – Who replies most, by seniority**

```
 seniority | contacts_reached | contacts_replied
-----------+------------------+------------------
 C-Level   |                4 |                4
 Director  |                4 |                2
 VP        |                2 |                2
 Manager   |                4 |                1
```

**Q12 – Running total of won revenue**

```sql
SELECT  closed_at, amount_inr,
        SUM(amount_inr) OVER (ORDER BY closed_at) AS cumulative_revenue_inr
FROM    deals
WHERE   stage = 'won'
ORDER BY closed_at;
```

```
 closed_at  | amount_inr | cumulative_revenue_inr
------------+------------+------------------------
 2026-08-05 |  300000.00 |              300000.00
 2026-08-10 |  150000.00 |              450000.00
 2026-08-20 |  450000.00 |              900000.00
 2026-09-15 |  900000.00 |             1800000.00
 2026-10-20 |  500000.00 |             2300000.00
```

**Q13 – Days from first message to deal**

```sql
WITH first_touch AS (
    SELECT campaign_id, contact_id, MIN(sent_at)::date AS first_sent
    FROM   outreach
    GROUP BY campaign_id, contact_id
)
SELECT  ct.first_name || ' ' || ct.last_name AS contact, ft.first_sent,
        d.created_at AS deal_created, d.created_at - ft.first_sent AS days_to_deal
FROM    deals d
JOIN    first_touch ft ON ft.campaign_id = d.campaign_id AND ft.contact_id = d.contact_id
JOIN    contacts ct    ON ct.contact_id  = d.contact_id
ORDER BY days_to_deal;
```

```
    contact    | first_sent | deal_created | days_to_deal
---------------+------------+--------------+--------------
 Fatima Khan   | 2026-07-03 | 2026-07-09   |            6
 Priya Nair    | 2026-09-02 | 2026-09-08   |            6
 Rohan Iyer    | 2026-07-15 | 2026-07-22   |            7
 Aarav Mehta   | 2026-07-01 | 2026-07-10   |            9
 ...
```

## Findings from the sample data

- LinkedIn outreach had the best reply rate (42.9% of messages), ahead of both email campaigns.
- All four C-level contacts who were reached replied, compared with one of four managers.
- Every reply came from the first or second message. No contact replied to a third follow-up, which suggests the sequence could stop at two steps.
- Deals were created 6–13 days after the first message.

---
All company and contact data in this project is fictional.
