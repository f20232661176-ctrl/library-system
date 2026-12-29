-- FILE 5 of 6: PL/pgSQL functions (called by the website), triggers and permissions.
-- TRANSACTIONS: each function call is one transaction. If any line raises an error,
-- everything the call already changed is rolled back.

-- ---------- TRIGGER: keep available_copies correct (data consistency) ----------
-- Works for every change to loans, even one typed directly in the SQL editor.
create or replace function fn_sync_copies()
returns trigger
language plpgsql
set search_path = public, extensions
as $$
declare
  v_old int;   -- book held by the old row, if it was not returned
  v_new int;   -- book held by the new row, if it is not returned
begin
  if tg_op <> 'INSERT' then
    if old.return_date is null then v_old := old.book_id; end if;
  end if;
  if tg_op <> 'DELETE' then
    if new.return_date is null then v_new := new.book_id; end if;
  end if;

  if v_old is distinct from v_new then
    if v_old is not null then
      update books set available_copies = available_copies + 1 where book_id = v_old;
    end if;
    if v_new is not null then
      update books set available_copies = available_copies - 1
       where book_id = v_new and available_copies > 0 and is_active;
      if not found then
        raise exception 'No copy of this book is available';
      end if;
    end if;
  end if;
  return null;
end;
$$;

create trigger trg_sync_copies
after insert or update or delete on loans
for each row execute function fn_sync_copies();

-- ---------- TRIGGER: record changes in the audit schema ----------
create or replace function audit.fn_log_change()
returns trigger
language plpgsql
security definer                 -- may write the log even though the website cannot
set search_path = audit
as $$
begin
  insert into audit.activity_log (table_name, action, row_data)
  values (tg_table_name, tg_op::audit.action,
          case when tg_op = 'DELETE' then to_jsonb(old) else to_jsonb(new) end);
  return null;
end;
$$;

create trigger trg_audit_books   after insert or update or delete on books
for each row execute function audit.fn_log_change();
create trigger trg_audit_members after insert or update or delete on members
for each row execute function audit.fn_log_change();
create trigger trg_audit_loans   after insert or update or delete on loans
for each row execute function audit.fn_log_change();

-- ---------- BORROW ----------
create or replace function borrow_book(p_book_id int, p_member_id int, p_staff_id int)
returns int
language plpgsql
set search_path = public, extensions
as $$
declare
  v_loan_id   int;
  v_available int;
begin
  -- FOR UPDATE locks the row, so two clicks at once are handled one after the other
  perform 1 from members where member_id = p_member_id for update;
  if not found then
    raise exception 'Member not found';
  end if;

  select available_copies into v_available
    from books where book_id = p_book_id and is_active for update;
  if not found then
    raise exception 'Book not found';
  end if;

  if exists (select 1 from loans where member_id = p_member_id and book_id = p_book_id and return_date is null) then
    raise exception 'This book is already on loan to this member';
  end if;
  if exists (select 1 from loans where member_id = p_member_id and return_date is null and due_date < fn_today()) then
    raise exception 'An overdue book must be returned before borrowing another';
  end if;
  if (select count(*) from loans where member_id = p_member_id and return_date is null) >= 3 then
    raise exception 'Limit of 3 books reached. Return one first';
  end if;
  if v_available < 1 then
    raise exception 'No copy of this book is available';
  end if;

  insert into loans (book_id, member_id, staff_id, loan_date, due_date)
  values (p_book_id, p_member_id, p_staff_id, fn_today(), fn_today() + 14)
  returning loan_id into v_loan_id;        -- trigger trg_sync_copies runs here
  return v_loan_id;
end;
$$;

-- ---------- RETURN ----------
create or replace function return_book(p_loan_id int)
returns int
language plpgsql
set search_path = public, extensions
as $$
declare
  v_due date;
begin
  update loans set return_date = fn_today()
   where loan_id = p_loan_id and return_date is null
  returning due_date into v_due;
  if not found then
    raise exception 'This loan is already returned or does not exist';
  end if;
  return fn_fine(v_due, fn_today());       -- fine in rupees
end;
$$;

-- ---------- ADD OR EDIT A BOOK (all steps succeed together, or none) ----------
create or replace function save_book(
  p_book_id int, p_title text, p_authors text[], p_category text, p_year int, p_total int)
returns int
language plpgsql
set search_path = public, extensions
as $$
declare
  v_book_id     int := p_book_id;
  v_category_id int;
  v_out         int;
  v_name        text;
  v_category    text := btrim(coalesce(p_category, ''));
begin
  if p_total is null or p_total < 1 then
    raise exception 'Total copies must be at least one';
  end if;
  if not exists (select 1 from unnest(p_authors) n where btrim(n) <> '') then
    raise exception 'Enter at least one author';
  end if;

  if v_category <> '' and lower(v_category) <> 'uncategorised' then
    insert into categories (name) values (v_category) on conflict (name) do nothing;
    select category_id into v_category_id from categories where name = v_category::citext;
  end if;

  if v_book_id is null then
    insert into books (title, published_year, category_id, total_copies, available_copies)
    values (btrim(p_title), p_year, v_category_id, p_total, p_total)
    returning book_id into v_book_id;
  else
    select total_copies - available_copies into v_out
      from books where book_id = v_book_id and is_active for update;
    if not found then
      raise exception 'Book not found';
    end if;
    if p_total < v_out then
      raise exception 'At least % copies are currently borrowed', v_out;
    end if;
    update books
       set title = btrim(p_title), published_year = p_year, category_id = v_category_id,
           total_copies = p_total, available_copies = p_total - v_out
     where book_id = v_book_id;
    delete from book_authors where book_id = v_book_id;
  end if;

  foreach v_name in array p_authors loop
    v_name := btrim(v_name);
    if v_name <> '' then
      insert into authors (name) values (v_name) on conflict (name) do nothing;
      insert into book_authors (book_id, author_id)
      select v_book_id, author_id from authors where name = v_name::citext
      on conflict do nothing;
    end if;
  end loop;
  return v_book_id;
end;
$$;

-- ---------- ARCHIVE (the Delete button) AND RESTORE ----------
create or replace function archive_book(p_book_id int)
returns void
language plpgsql
set search_path = public, extensions
as $$
declare
  v_out int;
begin
  select total_copies - available_copies into v_out
    from books where book_id = p_book_id and is_active for update;
  if not found then
    raise exception 'Book not found';
  end if;
  if v_out > 0 then
    raise exception 'This book cannot be deleted: % copies are still borrowed', v_out;
  end if;
  update books set is_active = false where book_id = p_book_id;
end;
$$;

create or replace function restore_book(p_book_id int)
returns void
language plpgsql
set search_path = public, extensions
as $$
begin
  update books set is_active = true where book_id = p_book_id and not is_active;
  if not found then
    raise exception 'Archived book not found';
  end if;
end;
$$;

-- ---------- REGISTER (member and password are saved together, or not at all) ----------
create or replace function register_member(p_name text, p_email text, p_city text, p_password_hash text)
returns int
language plpgsql
set search_path = public, extensions
as $$
declare
  v_member_id int;
begin
  if exists (select 1 from members where email = p_email::citext) then
    raise exception 'That email is already registered';
  end if;
  insert into members (full_name, email, city)
  values (btrim(p_name), lower(btrim(p_email)), btrim(p_city))
  returning member_id into v_member_id;
  insert into member_accounts (member_id, password_hash) values (v_member_id, p_password_hash);
  return v_member_id;
end;
$$;

-- ---------- STORED PROCEDURE: give a member more days (run with CALL) ----------
create or replace procedure pr_extend_due_date(p_loan_id int, p_days int)
language plpgsql
set search_path = public, extensions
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

-- ---------- SECURITY: only our server (secret key) can reach the data ----------
alter table authors         enable row level security;
alter table categories      enable row level security;
alter table books           enable row level security;
alter table book_authors    enable row level security;
alter table members         enable row level security;
alter table member_accounts enable row level security;
alter table staff           enable row level security;
alter table loans           enable row level security;

revoke all on all tables in schema public from anon, authenticated;
grant usage on schema public, extensions to service_role;
grant select, insert, update, delete on authors, categories, books, book_authors, members, member_accounts, staff, loans to service_role;
grant usage, select on all sequences in schema public to service_role;
grant select on v_books, v_archived_books, v_loans, v_stats, v_category_counts,
  r01_inner_join, r02_left_join, r03_right_join, r04_full_join, r05_self_join, r06_cross_join,
  r07_many_to_many, r08_multi_join, r09_anti_join, r10_group_having, r11_subquery, r12_cte,
  r13_recursive_cte to service_role;

revoke execute on all functions in schema public from public, anon, authenticated;
revoke execute on all procedures in schema public from public, anon, authenticated;
grant execute on function fn_today(), fn_fine(date, date), borrow_book(int, int, int), return_book(int),
  save_book(int, text, text[], text, int, int), archive_book(int), restore_book(int),
  register_member(text, text, text, text) to service_role;

-- tell the Supabase API to notice the new tables and functions
notify pgrst, 'reload schema';

-- ---------- ROLLBACK DEMO for the viva ----------
-- After file 06, copy these lines into a new query, remove the leading "--" and run
-- them one block at a time, or all together.
--
-- begin;
--   update books set total_copies = total_copies + 5, available_copies = available_copies + 5 where book_id = 3;
--   savepoint after_first_change;
--   update books set title = 'Wrong title' where book_id = 3;
--   rollback to savepoint after_first_change;   -- undoes only the title change
--   select title, total_copies from books where book_id = 3;
-- rollback;                                      -- undoes everything
-- select title, total_copies from books where book_id = 3;
--
-- Automatic rollback: the year breaks chk_books_year AFTER the category was inserted,
-- so the whole call is undone and the category is not saved either.
-- select save_book(null, 'Demo', array['Demo Author'], 'Demo Category', 1000, 1);
-- select * from categories where name = 'Demo Category';   -- no rows
