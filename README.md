# Library Management System

Advanced Database project. Database: Supabase (PostgreSQL). Website and API: Vercel.

## Setup
1. Supabase SQL Editor: run `supabase/1_tables.sql`, then `2_data.sql`, then `3_views.sql`. On an existing installation, rerun `3_views.sql` and run `4_member_accounts.sql` to add member sign-in without resetting the database.
2. Push this folder to GitHub.
3. Import the repo in Vercel and add `SUPABASE_URL`, `SUPABASE_SECRET_KEY`, `ADMIN_PASSWORD`, and `SESSION_SECRET` (at least 32 random characters).
4. Deploy.

## Accounts and roles
- Visitors can browse the public catalog.
- Members register with their name, email, city, and a password, then borrow books and view only their own loans.
- Administrators sign in from the Account page with `ADMIN_PASSWORD`. They can edit the catalog, view all loans and reports, and process returns.
- Password hashes are stored in `member_accounts`; the server signs HTTP-only role sessions using `SESSION_SECRET`. Keep both secrets private and never expose the Supabase secret key to the browser.

## Folders
- `supabase/` database code (SQL)
- `api/` back end (Vercel functions)
- `public/` front end (HTML, CSS, JavaScript)
