-- Sample data (fictional companies and people)

INSERT INTO companies (name, industry, country, employee_count) VALUES
('Brightline Logistics', 'Logistics',   'India', 1200),   -- 1
('Kavya Health',         'Healthcare',  'India',  450),   -- 2
('Northwind Retail',     'Retail',      'UK',    3000),   -- 3
('Finora Capital',       'Finance',     'India',  800),   -- 4
('Peakstack Software',   'SaaS',        'USA',    220),   -- 5
('Greenfield Agro',      'Agriculture', 'India',  150),   -- 6
('Urbanest Realty',      'Real Estate', 'UAE',    600),   -- 7
('Solace Insurance',     'Finance',     'UK',    2100);   -- 8 (no contacts yet)

INSERT INTO contacts (company_id, first_name, last_name, email, job_title, seniority) VALUES
(1, 'Aarav',  'Mehta',    'aarav.mehta@brightline.example',   'VP Operations',         'VP'),                     -- 1
(1, 'Neha',   'Sharma',   'neha.sharma@brightline.example',   'Procurement Manager',   'Manager'),                -- 2
(2, 'Rohan',  'Iyer',     'rohan.iyer@kavyahealth.example',   'CTO',                   'C-Level'),                -- 3
(2, 'Priya',  'Nair',     'priya.nair@kavyahealth.example',   'Head of IT',            'Director'),               -- 4
(3, 'James',  'Walker',   'james.walker@northwind.example',   'Director of Sourcing',  'Director'),               -- 5
(3, 'Emily',  'Clarke',   'emily.clarke@northwind.example',   'Category Manager',      'Manager'),                -- 6
(4, 'Vikram', 'Rao',      'vikram.rao@finora.example',        'CFO',                   'C-Level'),                -- 7
(4, 'Ananya', 'Gupta',    'ananya.gupta@finora.example',      'Finance Manager',       'Manager'),                -- 8
(5, 'Sarah',  'Johnson',  'sarah.johnson@peakstack.example',  'CEO',                   'C-Level'),                -- 9
(5, 'Daniel', 'Lee',      'daniel.lee@peakstack.example',     'Head of Growth',        'Director'),               -- 10
(6, 'Karan',  'Patel',    'karan.patel@greenfield.example',   'Founder',               'C-Level'),                -- 11
(7, 'Omar',   'Haddad',   'omar.haddad@urbanest.example',     'Operations Director',   'Director'),               -- 12
(7, 'Fatima', 'Khan',     'fatima.khan@urbanest.example',     'Procurement Lead',      'Manager'),                -- 13
(3, 'Oliver', 'Brown',    'oliver.brown@northwind.example',   'VP Supply Chain',       'VP'),                     -- 14
(1, 'Sneha',  'Kulkarni', 'sneha.kulkarni@brightline.example','Business Analyst',      'Individual Contributor'); -- 15

INSERT INTO campaigns (name, channel, start_date, end_date) VALUES
('Q3 Procurement Outreach', 'email',    '2026-07-01', '2026-08-15'),  -- 1
('Q3 LinkedIn Founders',    'linkedin', '2026-07-15', '2026-08-31'),  -- 2
('Q4 Finance Leaders',      'email',    '2026-09-01', '2026-10-31');  -- 3

INSERT INTO outreach (campaign_id, contact_id, step_number, sent_at, opened, replied) VALUES
-- Campaign 1: Q3 Procurement Outreach (email)
(1,  1, 1, '2026-07-01 10:00', TRUE,  FALSE),
(1,  1, 2, '2026-07-04 10:00', TRUE,  TRUE),
(1,  2, 1, '2026-07-01 10:05', TRUE,  FALSE),
(1,  2, 2, '2026-07-04 10:05', FALSE, FALSE),
(1,  2, 3, '2026-07-08 10:05', FALSE, FALSE),
(1,  5, 1, '2026-07-02 11:00', TRUE,  TRUE),
(1,  6, 1, '2026-07-02 11:05', FALSE, FALSE),
(1,  6, 2, '2026-07-05 11:05', TRUE,  FALSE),
(1,  6, 3, '2026-07-09 11:05', FALSE, FALSE),
(1, 13, 1, '2026-07-03 09:30', TRUE,  TRUE),
(1, 14, 1, '2026-07-03 09:35', TRUE,  FALSE),
(1, 14, 2, '2026-07-06 09:35', TRUE,  TRUE),
(1, 12, 1, '2026-07-03 09:40', FALSE, FALSE),
(1, 12, 2, '2026-07-06 09:40', FALSE, FALSE),
-- Campaign 2: Q3 LinkedIn Founders
(2,  3, 1, '2026-07-15 12:00', TRUE,  TRUE),
(2,  9, 1, '2026-07-15 12:10', TRUE,  FALSE),
(2,  9, 2, '2026-07-20 12:10', TRUE,  TRUE),
(2, 11, 1, '2026-07-16 14:00', TRUE,  TRUE),
(2, 10, 1, '2026-07-16 14:10', FALSE, FALSE),
(2, 10, 2, '2026-07-21 14:10', FALSE, FALSE),
(2, 12, 1, '2026-07-17 15:00', TRUE,  FALSE),
-- Campaign 3: Q4 Finance Leaders (email)
(3,  7, 1, '2026-09-01 10:00', TRUE,  FALSE),
(3,  7, 2, '2026-09-05 10:00', TRUE,  TRUE),
(3,  8, 1, '2026-09-01 10:05', FALSE, FALSE),
(3,  8, 2, '2026-09-05 10:05', FALSE, FALSE),
(3,  8, 3, '2026-09-10 10:05', TRUE,  FALSE),
(3,  4, 1, '2026-09-02 11:00', TRUE,  TRUE),
(3,  1, 1, '2026-09-02 11:05', TRUE,  FALSE),
(3,  9, 1, '2026-09-03 09:00', FALSE, FALSE),
(3,  9, 2, '2026-09-08 09:00', TRUE,  FALSE);

INSERT INTO deals (contact_id, campaign_id, stage, amount_inr, created_at, closed_at) VALUES
( 1, 1, 'won',          450000, '2026-07-10', '2026-08-20'),
( 5, 1, 'proposal',    1200000, '2026-07-12', NULL),
(13, 1, 'won',          300000, '2026-07-09', '2026-08-05'),
(14, 1, 'lost',         800000, '2026-07-15', '2026-09-01'),
( 3, 2, 'negotiation',  650000, '2026-07-22', NULL),
( 9, 2, 'won',          900000, '2026-07-28', '2026-09-15'),
(11, 2, 'won',          150000, '2026-07-25', '2026-08-10'),
( 7, 3, 'discovery',   2000000, '2026-09-10', NULL),
( 4, 3, 'won',          500000, '2026-09-08', '2026-10-20'),
( 6, NULL, 'discovery', 250000, '2026-10-05', NULL);   -- inbound deal, no campaign
