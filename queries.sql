-- =====================================================================
-- Business questions answered with SQL  (PostgreSQL)
-- =====================================================================

-- Q1. List every contact with their company and industry.            [INNER JOIN]
SELECT  ct.first_name || ' ' || ct.last_name AS contact,
        ct.job_title,
        co.name      AS company,
        co.industry
FROM    contacts ct
JOIN    companies co ON co.company_id = ct.company_id
ORDER BY co.name, contact;

-- Q2. Which companies have no contacts yet?                          [LEFT JOIN + IS NULL]
SELECT  co.name, co.industry, co.country
FROM    companies co
LEFT JOIN contacts ct ON ct.company_id = co.company_id
WHERE   ct.contact_id IS NULL;

-- Q3. Which contacts have never been reached by any campaign?        [NOT EXISTS]
SELECT  ct.first_name || ' ' || ct.last_name AS contact, ct.email
FROM    contacts ct
WHERE   NOT EXISTS (SELECT 1 FROM outreach o WHERE o.contact_id = ct.contact_id);

-- Q4. Messages sent, open rate and reply rate per campaign.          [GROUP BY + conditional aggregation]
SELECT  c.name AS campaign,
        c.channel,
        COUNT(*)                                                         AS messages_sent,
        ROUND(100.0 * SUM(CASE WHEN o.opened  THEN 1 ELSE 0 END) / COUNT(*), 1) AS open_rate_pct,
        ROUND(100.0 * SUM(CASE WHEN o.replied THEN 1 ELSE 0 END) / COUNT(*), 1) AS reply_rate_pct
FROM    campaigns c
JOIN    outreach  o ON o.campaign_id = c.campaign_id
GROUP BY c.campaign_id, c.name, c.channel
ORDER BY reply_rate_pct DESC;

-- Q5. Campaigns where at least half the contacts replied.            [VIEW + WHERE]
SELECT  name, contacts_reached, contacts_replied, reply_rate_pct
FROM    v_campaign_performance
WHERE   reply_rate_pct >= 50
ORDER BY reply_rate_pct DESC;

-- Q6. Reply rate by seniority level.                                 [JOIN + GROUP BY + HAVING]
SELECT  ct.seniority,
        COUNT(DISTINCT ct.contact_id)                                   AS contacts_reached,
        COUNT(DISTINCT ct.contact_id) FILTER (WHERE o.replied)          AS contacts_replied
FROM    contacts ct
JOIN    outreach o ON o.contact_id = ct.contact_id
GROUP BY ct.seniority
HAVING  COUNT(DISTINCT ct.contact_id) >= 2
ORDER BY contacts_replied DESC;

-- Q7. Contacts reached in more than one campaign.                    [GROUP BY + HAVING COUNT DISTINCT]
SELECT  ct.first_name || ' ' || ct.last_name AS contact,
        COUNT(DISTINCT o.campaign_id)        AS campaigns
FROM    contacts ct
JOIN    outreach o ON o.contact_id = ct.contact_id
GROUP BY ct.contact_id, ct.first_name, ct.last_name
HAVING  COUNT(DISTINCT o.campaign_id) > 1;

-- Q8. Won revenue by industry.                                       [3-table JOIN + aggregation]
SELECT  co.industry,
        COUNT(*)           AS deals_won,
        SUM(d.amount_inr)  AS revenue_inr
FROM    deals d
JOIN    contacts  ct ON ct.contact_id = d.contact_id
JOIN    companies co ON co.company_id = ct.company_id
WHERE   d.stage = 'won'
GROUP BY co.industry
ORDER BY revenue_inr DESC;

-- Q9. Deals larger than the average deal size.                       [scalar subquery]
SELECT  d.deal_id, ct.first_name || ' ' || ct.last_name AS contact, d.stage, d.amount_inr
FROM    deals d
JOIN    contacts ct ON ct.contact_id = d.contact_id
WHERE   d.amount_inr > (SELECT AVG(amount_inr) FROM deals)
ORDER BY d.amount_inr DESC;

-- Q10. Sales funnel: deals and value at each stage, in pipeline order. [CASE in ORDER BY]
SELECT  stage,
        COUNT(*)          AS deals,
        SUM(amount_inr)   AS value_inr
FROM    deals
GROUP BY stage
ORDER BY CASE stage
            WHEN 'discovery'   THEN 1
            WHEN 'proposal'    THEN 2
            WHEN 'negotiation' THEN 3
            WHEN 'won'         THEN 4
            WHEN 'lost'        THEN 5
         END;

-- Q11. Rank deals by size inside each campaign.                      [window: RANK() OVER PARTITION BY]
SELECT  COALESCE(c.name, 'Inbound') AS campaign,
        ct.first_name || ' ' || ct.last_name AS contact,
        d.amount_inr,
        RANK() OVER (PARTITION BY d.campaign_id ORDER BY d.amount_inr DESC) AS rank_in_campaign
FROM    deals d
JOIN    contacts ct      ON ct.contact_id = d.contact_id
LEFT JOIN campaigns c    ON c.campaign_id = d.campaign_id
ORDER BY campaign, rank_in_campaign;

-- Q12. Running total of won revenue by close date.                   [window: SUM() OVER ORDER BY]
SELECT  closed_at,
        amount_inr,
        SUM(amount_inr) OVER (ORDER BY closed_at) AS cumulative_revenue_inr
FROM    deals
WHERE   stage = 'won'
ORDER BY closed_at;

-- Q13. Days from first message to deal creation, per deal.           [CTE + MIN + date arithmetic]
WITH first_touch AS (
    SELECT  campaign_id, contact_id, MIN(sent_at)::date AS first_sent
    FROM    outreach
    GROUP BY campaign_id, contact_id
)
SELECT  ct.first_name || ' ' || ct.last_name AS contact,
        ft.first_sent,
        d.created_at                AS deal_created,
        d.created_at - ft.first_sent AS days_to_deal
FROM    deals d
JOIN    first_touch ft ON ft.campaign_id = d.campaign_id AND ft.contact_id = d.contact_id
JOIN    contacts ct    ON ct.contact_id  = d.contact_id
ORDER BY days_to_deal;

-- Q14. Which sequence step produces the reply?                       [GROUP BY on step]
SELECT  step_number,
        COUNT(*)                        AS messages_sent,
        COUNT(*) FILTER (WHERE replied) AS replies
FROM    outreach
GROUP BY step_number
ORDER BY step_number;

-- Q15. Latest message sent to each contact.                          [window: ROW_NUMBER() to pick top-1 per group]
WITH ranked AS (
    SELECT  o.*,
            ROW_NUMBER() OVER (PARTITION BY o.contact_id ORDER BY o.sent_at DESC) AS rn
    FROM    outreach o
)
SELECT  ct.first_name || ' ' || ct.last_name AS contact,
        c.name        AS campaign,
        r.step_number,
        r.sent_at     AS last_contacted,
        r.replied
FROM    ranked r
JOIN    contacts  ct ON ct.contact_id = r.contact_id
JOIN    campaigns c  ON c.campaign_id = r.campaign_id
WHERE   r.rn = 1
ORDER BY r.sent_at DESC;

-- Q16. Monthly outreach volume.                                      [DATE_TRUNC + GROUP BY]
SELECT  TO_CHAR(DATE_TRUNC('month', sent_at), 'YYYY-MM') AS month,
        COUNT(*) AS messages_sent
FROM    outreach
GROUP BY DATE_TRUNC('month', sent_at)
ORDER BY month;
