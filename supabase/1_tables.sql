-- FILE 1 of 3: tables, constraints, indexes, function, procedure, triggers
-- Run this first in Supabase > SQL Editor. Safe to run again (it rebuilds everything).

drop table if exists loans, book_authors, books, authors, categories, member_accounts, members, staff cascade;

-- ---------- TABLES ----------
create table authors (
  author_id  int generated always as identity primary key,
  name       text not null unique,
  country    text not null
);

create table categories (
  category_id int generated always as identity primary key,
  name        text not null unique
);

create table books (
  book_id          int generated always as identity primary key,
  title            text not null,
  published_year   int  not null check (published_year between 1400 and 2100),
  category_id      int  references categories(category_id),   -- may be NULL (not yet sorted)
  total_copies     int  not null check (total_copies > 0),
  available_copies int  not null check (available_copies >= 0),
  check (available_copies <= total_copies)
);

-- Junction table: one book has many authors, one author has many books (many-to-many)
create table book_authors (
  book_id   int not null references books(book_id)   on delete cascade,
  author_id int not null references authors(author_id) on delete cascade,
  primary key (book_id, author_id)                    -- composite primary key
);

create table members (
  member_id int generated always as identity primary key,
  full_name text not null,
  email     text not null unique,
  city      text not null,
  joined_on date not null default current_date
);

create table member_accounts (
  member_id    int primary key references members(member_id) on delete cascade,
  email        text not null unique,
  password_hash text not null
);

create table staff (
  staff_id      int generated always as identity primary key,
  full_name     text not null,
  job_title     text not null,
  supervisor_id int references staff(staff_id)        -- points to the same table (self join)
);

create table loans (
  loan_id     int generated always as identity primary key,
  book_id     int  not null references books(book_id),
  member_id   int  not null references members(member_id),
  staff_id    int  not null references staff(staff_id),
  loan_date   date not null default current_date,
  due_date    date not null,
  return_date date,                                   -- NULL means not returned yet
  check (due_date >= loan_date),
  check (return_date is null or return_date >= loan_date)
);

-- ---------- INDEXES (make joins and searches faster) ----------
create index idx_books_category     on books(category_id);
create index idx_book_authors_author on book_authors(author_id);
create index idx_loans_book         on loans(book_id);
create index idx_loans_member       on loans(member_id);
create index idx_loans_staff        on loans(staff_id);
-- Partial unique index: a member cannot hold two copies of the same book at once
create unique index uq_one_open_loan on loans(book_id, member_id) where return_date is null;

-- ---------- USER-DEFINED FUNCTION: fine is Rs 20 per day late ----------
create or replace function fn_fine(p_due date, p_returned date)
returns int
language sql stable
set search_path = public
as $$
  select greatest(coalesce(p_returned, current_date) - p_due, 0) * 20;
$$;

-- ---------- STORED PROCEDURE: give a member more days (run with CALL) ----------
create or replace procedure pr_extend_due_date(p_loan_id int, p_days int)
language plpgsql
set search_path = public
as $$
begin
  if p_days is null or p_days < 1 then
    raise exception 'Days must be 1 or more';
  end if;
  update loans set due_date = due_date + p_days
   where loan_id = p_loan_id and return_date is null;
  if not found then
    raise exception 'No open loan with id %', p_loan_id;
  end if;
end;
$$;

-- ---------- TRIGGER 1: a new loan takes one copy off the shelf ----------
create or replace function fn_take_copy()
returns trigger
language plpgsql
set search_path = public
as $$
begin
  if new.return_date is null then
    update books set available_copies = available_copies - 1
     where book_id = new.book_id and available_copies > 0;
    if not found then
      raise exception 'No copy of this book is available';
    end if;
  end if;
  return new;
end;
$$;

create trigger trg_take_copy
before insert on loans
for each row execute function fn_take_copy();

-- ---------- TRIGGER 2: returning a book puts the copy back ----------
create or replace function fn_give_copy_back()
returns trigger
language plpgsql
set search_path = public
as $$
begin
  if old.return_date is null and new.return_date is not null then
    update books set available_copies = available_copies + 1
     where book_id = new.book_id;
  end if;
  return new;
end;
$$;

create trigger trg_give_copy_back
after update of return_date on loans
for each row execute function fn_give_copy_back();

-- ---------- SECURITY: only our server (secret key) can reach the data ----------
alter table authors      enable row level security;
alter table categories   enable row level security;
alter table books        enable row level security;
alter table book_authors enable row level security;
alter table members      enable row level security;
alter table member_accounts enable row level security;
alter table staff        enable row level security;
alter table loans        enable row level security;

revoke all on authors, categories, books, book_authors, members, member_accounts, staff, loans from anon, authenticated;
grant usage on schema public to service_role;
grant select, insert, update, delete on authors, categories, books, book_authors, members, member_accounts, staff, loans to service_role;
grant usage, select on all sequences in schema public to service_role;
