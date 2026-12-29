-- FILE 2 of 6: tables with primary keys, foreign keys, NOT NULL and DEFAULT.
-- CHECK and UNIQUE rules are added by name in file 03.

create table authors (
  author_id int generated always as identity primary key,
  name      extensions.citext not null,
  country   text not null default 'Unknown'
);

create table categories (
  category_id int generated always as identity primary key,
  name        extensions.citext not null
);

create table books (
  book_id          int generated always as identity primary key,
  title            text not null,
  published_year   int  not null,
  category_id      int  references categories(category_id),   -- NULL = not sorted yet
  total_copies     int  not null,
  available_copies int  not null,
  is_active        boolean not null default true              -- false = archived (hidden, history kept)
);

-- Junction table: one book has many authors, one author has many books
create table book_authors (
  book_id   int not null references books(book_id)     on delete cascade,
  author_id int not null references authors(author_id) on delete cascade,
  primary key (book_id, author_id)
);

create table members (
  member_id int generated always as identity primary key,
  full_name text not null,
  email     extensions.citext not null,
  city      text not null,
  joined_on date not null default fn_today()
);

-- The email lives only in members, so it is never stored twice (normalisation)
create table member_accounts (
  member_id     int primary key references members(member_id) on delete cascade,
  password_hash text not null
);

create table staff (
  staff_id      int generated always as identity primary key,
  full_name     text not null,
  job_title     text not null,
  supervisor_id int references staff(staff_id)    -- points to the same table (self join)
);

create table loans (
  loan_id     int generated always as identity primary key,
  book_id     int  not null references books(book_id),
  member_id   int  not null references members(member_id),
  staff_id    int  not null references staff(staff_id),
  loan_date   date not null default fn_today(),
  due_date    date not null,
  return_date date                                -- NULL = not returned yet
);

-- Every change to books, members and loans is recorded here by triggers
create table audit.activity_log (
  log_id     bigint generated always as identity primary key,
  table_name text not null,
  action     audit.action not null,
  row_data   jsonb not null,
  changed_at timestamptz not null default now()
);
