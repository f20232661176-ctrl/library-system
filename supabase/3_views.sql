-- FILE 3 of 3: views and the functions the website calls. Run after file 2.

-- ---------- VIEWS used by the website ----------
create or replace view v_books with (security_invoker = true) as
select b.book_id, b.title, b.published_year,
       coalesce(c.name, 'Uncategorised') as category,
       string_agg(a.name, ', ' order by a.name) as authors,
       b.total_copies, b.available_copies
from books b
left join categories c    on c.category_id = b.category_id
left join book_authors ba on ba.book_id = b.book_id
left join authors a       on a.author_id = ba.author_id
group by b.book_id, b.title, b.published_year, c.name, b.total_copies, b.available_copies;

create or replace view v_loans with (security_invoker = true) as
select l.loan_id, b.title, m.full_name as member, s.full_name as issued_by,
       l.loan_date, l.due_date, l.return_date,
       case
         when l.return_date is not null then 'Returned'
         when l.due_date < current_date then 'Overdue'
         else 'Active'
       end as status,
       fn_fine(l.due_date, l.return_date) as fine,
       l.member_id
from loans l
join books b   on b.book_id = l.book_id
join members m on m.member_id = l.member_id
join staff s   on s.staff_id = l.staff_id;

create or replace view v_stats with (security_invoker = true) as
select (select count(*) from books)                        as titles,
       (select sum(available_copies) from books)           as copies_available,
       (select count(*) from members)                      as members,
       (select count(*) from loans where return_date is null) as books_out,
       (select count(*) from loans where return_date is null and due_date < current_date) as overdue;

create or replace view v_category_counts with (security_invoker = true) as
select c.name as category, count(b.book_id) as books
from categories c
left join books b on b.category_id = c.category_id
group by c.category_id, c.name
order by books desc, c.name;

-- ---------- FUNCTIONS called by the website (each call is one transaction) ----------
create or replace function set_book_copy_count(p_book_id int, p_total_copies int)
returns void
language plpgsql
set search_path = public
as $$
declare
  v_total int;
  v_available int;
  v_checked_out int;
begin
  if p_total_copies is null or p_total_copies < 1 then
    raise exception 'Total copies must be at least one';
  end if;
  select total_copies, available_copies into v_total, v_available
    from books where book_id = p_book_id for update;
  if not found then
    raise exception 'Book not found';
  end if;
  v_checked_out := v_total - v_available;
  if p_total_copies < v_checked_out then
    raise exception 'At least % copies are currently borrowed', v_checked_out;
  end if;
  update books
     set total_copies = p_total_copies,
         available_copies = p_total_copies - v_checked_out
   where book_id = p_book_id;
end;
$$;

create or replace function borrow_book(p_book_id int, p_member_id int, p_staff_id int)
returns int
language plpgsql
set search_path = public
as $$
declare
  v_loan_id int;
begin
  -- lock this member's row so two clicks at once cannot both pass the limit check
  perform 1 from members where member_id = p_member_id for update;
  if not found then
    raise exception 'Member not found';
  end if;
  if (select count(*) from loans where member_id = p_member_id and return_date is null) >= 3 then
    raise exception 'This member already has 3 books. Return one first';
  end if;

  insert into loans (book_id, member_id, staff_id, loan_date, due_date)
  values (p_book_id, p_member_id, p_staff_id, current_date, current_date + 14)
  returning loan_id into v_loan_id;        -- trigger trg_take_copy runs here

  return v_loan_id;
end;
$$;

create or replace function return_book(p_loan_id int)
returns int
language plpgsql
set search_path = public
as $$
declare
  v_due date;
begin
  update loans set return_date = current_date
   where loan_id = p_loan_id and return_date is null
  returning due_date into v_due;           -- trigger trg_give_copy_back runs here

  if not found then
    raise exception 'This loan is already returned or does not exist';
  end if;
  return fn_fine(v_due, current_date);     -- fine in rupees
end;
$$;

-- ---------- JOIN LAB: one view for each query shown on the website ----------

-- INNER JOIN: Books with their category
create or replace view r01_inner_join with (security_invoker = true) as
select b.title, c.name as category
from books b
inner join categories c on c.category_id = b.category_id
order by c.name, b.title;

-- LEFT JOIN: Every member and how many loans they made
create or replace view r02_left_join with (security_invoker = true) as
select m.full_name, m.city, count(l.loan_id) as total_loans
from members m
left join loans l on l.member_id = m.member_id
group by m.member_id, m.full_name, m.city
order by total_loans desc, m.full_name;

-- RIGHT JOIN: Every author and their books
create or replace view r03_right_join with (security_invoker = true) as
select b.title, a.name as author
from books b
inner join book_authors ba on ba.book_id = b.book_id
right join authors a on a.author_id = ba.author_id
order by b.title nulls first, a.name;

-- FULL OUTER JOIN: Books and categories, matched or not
create or replace view r04_full_join with (security_invoker = true) as
select b.title, c.name as category
from books b
full outer join categories c on c.category_id = b.category_id
order by (b.book_id is not null and c.category_id is not null), category, b.title;

-- SELF JOIN: Staff and their supervisor
create or replace view r05_self_join with (security_invoker = true) as
select e.full_name as employee, e.job_title, s.full_name as supervisor
from staff e
left join staff s on s.staff_id = e.supervisor_id
order by e.staff_id;

-- CROSS JOIN: Every city paired with every category
create or replace view r06_cross_join with (security_invoker = true) as
select cities.city, c.name as category
from (select distinct city from members) as cities
cross join categories c
order by cities.city, c.name;

-- MANY TO MANY: Books with all their authors
create or replace view r07_many_to_many with (security_invoker = true) as
select b.title, string_agg(a.name, ', ' order by a.name) as authors
from books b
join book_authors ba on ba.book_id = b.book_id
join authors a on a.author_id = ba.author_id
group by b.book_id, b.title
order by b.title;

-- 4 TABLE JOIN: Books that are out right now
create or replace view r08_multi_join with (security_invoker = true) as
select l.loan_id, b.title, m.full_name as member, s.full_name as issued_by, l.due_date
from loans l
join books b   on b.book_id = l.book_id
join members m on m.member_id = l.member_id
join staff s   on s.staff_id = l.staff_id
where l.return_date is null
order by l.due_date;

-- ANTI JOIN: Members who never borrowed
create or replace view r09_anti_join with (security_invoker = true) as
select m.full_name, m.email, m.joined_on
from members m
left join loans l on l.member_id = m.member_id
where l.loan_id is null
order by m.full_name;

-- GROUP BY + HAVING: Members with 2 or more loans
create or replace view r10_group_having with (security_invoker = true) as
select m.full_name, count(*) as total_loans
from members m
join loans l on l.member_id = m.member_id
group by m.member_id, m.full_name
having count(*) >= 2
order by total_loans desc, m.full_name;

-- NESTED SUBQUERY: Books borrowed more than average
create or replace view r11_subquery with (security_invoker = true) as
select b.title, count(*) as times_borrowed
from books b
join loans l on l.book_id = b.book_id
group by b.book_id, b.title
having count(*) > (
  select avg(cnt)
  from (select count(*) as cnt from loans group by book_id) as per_book
)
order by times_borrowed desc, b.title;

-- CTE (WITH): Total fine for each member
create or replace view r12_cte with (security_invoker = true) as
with loan_fines as (
  select member_id, fn_fine(due_date, return_date) as fine
  from loans
)
select m.full_name, sum(f.fine) as total_fine_rs
from members m
join loan_fines f on f.member_id = m.member_id
group by m.member_id, m.full_name
having sum(f.fine) > 0
order by total_fine_rs desc;

-- RECURSIVE CTE: Staff hierarchy levels
create or replace view r13_recursive_cte with (security_invoker = true) as
with recursive tree as (
  select staff_id, full_name, 1 as level, full_name as chain
  from staff
  where supervisor_id is null
  union all
  select s.staff_id, s.full_name, t.level + 1, t.chain || ' > ' || s.full_name
  from staff s
  join tree t on t.staff_id = s.supervisor_id
)
select level, full_name, chain
from tree
order by chain;

-- ---------- PERMISSIONS: only our server may read views and run these ----------
revoke all on v_books, v_loans, v_stats, v_category_counts, r01_inner_join, r02_left_join, r03_right_join, r04_full_join, r05_self_join, r06_cross_join, r07_many_to_many, r08_multi_join, r09_anti_join, r10_group_having, r11_subquery, r12_cte, r13_recursive_cte from anon, authenticated;
grant select on v_books, v_loans, v_stats, v_category_counts, r01_inner_join, r02_left_join, r03_right_join, r04_full_join, r05_self_join, r06_cross_join, r07_many_to_many, r08_multi_join, r09_anti_join, r10_group_having, r11_subquery, r12_cte, r13_recursive_cte to service_role;

revoke execute on function set_book_copy_count(int,int), borrow_book(int,int,int), return_book(int), fn_fine(date,date) from public, anon, authenticated;
grant execute on function set_book_copy_count(int,int), borrow_book(int,int,int), return_book(int), fn_fine(date,date) to service_role;
revoke execute on procedure pr_extend_due_date(int,int) from public, anon, authenticated;

-- tell the Supabase API to notice the new views
notify pgrst, 'reload schema';
