# Library Management System

Advanced Database project. Database: Supabase (PostgreSQL). Website and API: Vercel.

## Setup
1. Supabase SQL Editor: run the files in `database/` in order, 01 to 06.
   **File 01 erases existing library data.**
2. Vercel environment variables: `SUPABASE_URL`, `SUPABASE_SECRET_KEY`, `ADMIN_PASSWORD`,
   `SESSION_SECRET` (at least 32 random characters).
3. Deploy.

## Database files
| File | Contents |
|---|---|
| 01_schema.sql | audit and analytics schemas, citext extension, ENUM types, date and fine helpers |
| 02_tables.sql | tables with primary keys, foreign keys, NOT NULL, DEFAULT |
| 03_rules.sql | named CHECK and UNIQUE rules, indexes |
| 04_queries_views.sql | website views, 13 join queries, popularity view |
| 05_logic.sql | functions, procedure, triggers, permissions, rollback demo |
| 06_seed.sql | sample data for testing |

## Rules of the library
- A member can have 3 books at a time, for 14 days each. Late fine: Rs 20 per day.
- A member with an overdue book cannot borrow until it is returned.
- "Delete" archives a book. It can be restored, and its loan history is kept.
- A book with copies still on loan cannot be deleted.
- Dates use Pakistan time.

## Folders
- `database/` SQL
- `api/` back end (Vercel functions)
- `public/` front end (HTML, CSS, JavaScript)
