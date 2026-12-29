-- FILE 3 of 6: named CHECK and UNIQUE rules (data integrity), then indexes.
-- A named rule shows its name in the error, so it is easy to see what was broken.

alter table authors
  add constraint uq_authors_name      unique (name),
  add constraint chk_authors_name     check (btrim(name::text) <> '');

alter table categories
  add constraint uq_categories_name   unique (name),
  add constraint chk_categories_name  check (btrim(name::text) <> '' and name <> 'Uncategorised'::extensions.citext);

alter table books
  add constraint chk_books_title      check (btrim(title) <> ''),
  add constraint chk_books_year       check (published_year between 1400 and 2100),
  add constraint chk_books_total      check (total_copies > 0),
  add constraint chk_books_available  check (available_copies between 0 and total_copies),
  -- a book can only be archived when every copy is back
  add constraint chk_books_archive    check (is_active or available_copies = total_copies);

alter table members
  add constraint uq_members_email     unique (email),
  add constraint chk_members_email    check (email::text like '%_@_%._%'),
  add constraint chk_members_name     check (btrim(full_name) <> '');

alter table loans
  add constraint chk_loans_due        check (due_date >= loan_date),
  add constraint chk_loans_return     check (return_date is null or return_date >= loan_date);

-- Partial unique indexes: the rule applies only to the rows in the WHERE part
create unique index uq_one_open_loan  on loans (book_id, member_id) where return_date is null;
create unique index uq_active_book    on books (lower(title), published_year) where is_active;

-- Indexes that make joins and searches faster
create index idx_books_category      on books(category_id);
create index idx_book_authors_author on book_authors(author_id);
create index idx_loans_book          on loans(book_id);
create index idx_loans_member        on loans(member_id);
create index idx_loans_staff         on loans(staff_id);
