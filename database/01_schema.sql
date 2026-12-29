-- FILE 1 of 6: schemas, extension, ENUM types and two small helper functions.
-- WARNING: this file starts a clean rebuild. It ERASES all library data.
-- Run files 01 to 06 in order in Supabase > SQL Editor.

drop table if exists loans, book_authors, books, authors, categories, member_accounts, members, staff cascade;
drop function if exists set_book_copy_count(int, int);
drop function if exists fn_take_copy();
drop function if exists fn_give_copy_back();
drop schema if exists audit cascade;
drop schema if exists analytics cascade;
drop type if exists loan_status cascade;

-- ---------- CUSTOM SCHEMAS ----------
create schema audit;       -- history of changes
create schema analytics;   -- summary views for reporting

-- ---------- EXTENSION: citext is text that ignores upper/lower case ----------
create schema if not exists extensions;
create extension if not exists citext with schema extensions;

-- ---------- ENUM TYPES: a column of this type only accepts these values ----------
create type loan_status  as enum ('Active', 'Overdue', 'Returned');
create type audit.action as enum ('INSERT', 'UPDATE', 'DELETE');

-- ---------- HELPERS (needed by the tables and views, so they are defined first) ----------
-- Today's date in Pakistan. The database clock itself runs on UTC.
create or replace function fn_today()
returns date
language sql stable
as $$ select (now() at time zone 'Asia/Karachi')::date; $$;

-- Fine is Rs 20 for each day late
create or replace function fn_fine(p_due date, p_returned date)
returns int
language sql stable
set search_path = public
as $$ select greatest(coalesce(p_returned, fn_today()) - p_due, 0) * 20; $$;
