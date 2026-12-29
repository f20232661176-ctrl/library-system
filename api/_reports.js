// The 13 queries shown in the Join Lab. Each id is also a view in database/04_queries_views.sql
export const reports = [
  {
    "id": "r01_inner_join",
    "kind": "INNER JOIN",
    "title": "Books with their category",
    "note": "Only rows that match on both sides. The book with no category is left out.",
    "sql": "select b.title, c.name as category\nfrom books b\ninner join categories c on c.category_id = b.category_id\nwhere b.is_active\norder by c.name, b.title;"
  },
  {
    "id": "r02_left_join",
    "kind": "LEFT JOIN",
    "title": "Every member and how many loans they made",
    "note": "All members stay, even the ones with no loans (they show 0).",
    "sql": "select m.full_name, m.city, count(l.loan_id) as total_loans\nfrom members m\nleft join loans l on l.member_id = m.member_id\ngroup by m.member_id, m.full_name, m.city\norder by total_loans desc, m.full_name;"
  },
  {
    "id": "r03_right_join",
    "kind": "RIGHT JOIN",
    "title": "Every author and their books",
    "note": "All authors stay (right side). An author with no book shows an empty title.",
    "sql": "select b.title, a.name as author\nfrom books b\ninner join book_authors ba on ba.book_id = b.book_id and b.is_active\nright join authors a on a.author_id = ba.author_id\norder by b.title nulls first, a.name;"
  },
  {
    "id": "r04_full_join",
    "kind": "FULL OUTER JOIN",
    "title": "Books and categories, matched or not",
    "note": "Keeps unmatched rows from both sides: a book with no category and a category with no book.",
    "sql": "select b.title, c.name as category\nfrom (select * from books where is_active) b\nfull outer join categories c on c.category_id = b.category_id\norder by (b.book_id is not null and c.category_id is not null), category, b.title;"
  },
  {
    "id": "r05_self_join",
    "kind": "SELF JOIN",
    "title": "Staff and their supervisor",
    "note": "The staff table is joined to itself. The head librarian has no supervisor.",
    "sql": "select e.full_name as employee, e.job_title, s.full_name as supervisor\nfrom staff e\nleft join staff s on s.staff_id = e.supervisor_id\norder by e.staff_id;"
  },
  {
    "id": "r06_cross_join",
    "kind": "CROSS JOIN",
    "title": "Every city paired with every category",
    "note": "No ON condition: each row on the left meets each row on the right.",
    "sql": "select cities.city, c.name as category\nfrom (select distinct city from members) as cities\ncross join categories c\norder by cities.city, c.name;"
  },
  {
    "id": "r07_many_to_many",
    "kind": "MANY TO MANY",
    "title": "Books with all their authors",
    "note": "Goes through the junction table book_authors, then joins the names into one line.",
    "sql": "select b.title, string_agg(a.name::text, ', ' order by a.name) as authors\nfrom books b\njoin book_authors ba on ba.book_id = b.book_id\njoin authors a on a.author_id = ba.author_id\nwhere b.is_active\ngroup by b.book_id, b.title\norder by b.title;"
  },
  {
    "id": "r08_multi_join",
    "kind": "4 TABLE JOIN",
    "title": "Books that are out right now",
    "note": "Joins loans, books, members and staff to turn ID numbers into readable names.",
    "sql": "select l.loan_id, b.title, m.full_name as member, s.full_name as issued_by, l.due_date\nfrom loans l\njoin books b   on b.book_id = l.book_id\njoin members m on m.member_id = l.member_id\njoin staff s   on s.staff_id = l.staff_id\nwhere l.return_date is null\norder by l.due_date;"
  },
  {
    "id": "r09_anti_join",
    "kind": "ANTI JOIN",
    "title": "Members who never borrowed",
    "note": "LEFT JOIN, then keep only the rows where nothing matched (IS NULL).",
    "sql": "select m.full_name, m.email, m.joined_on\nfrom members m\nleft join loans l on l.member_id = m.member_id\nwhere l.loan_id is null\norder by m.full_name;"
  },
  {
    "id": "r10_group_having",
    "kind": "GROUP BY + HAVING",
    "title": "Members with 2 or more loans",
    "note": "WHERE filters rows before grouping. HAVING filters the groups after counting.",
    "sql": "select m.full_name, count(*) as total_loans\nfrom members m\njoin loans l on l.member_id = m.member_id\ngroup by m.member_id, m.full_name\nhaving count(*) >= 2\norder by total_loans desc, m.full_name;"
  },
  {
    "id": "r11_subquery",
    "kind": "NESTED SUBQUERY",
    "title": "Books borrowed more than average",
    "note": "The inner query finds the average loans per borrowed book. The outer query compares with it.",
    "sql": "select b.title, count(*) as times_borrowed\nfrom books b\njoin loans l on l.book_id = b.book_id\ngroup by b.book_id, b.title\nhaving count(*) > (\n  select avg(cnt)\n  from (select count(*) as cnt from loans group by book_id) as per_book\n)\norder by times_borrowed desc, b.title;"
  },
  {
    "id": "r12_cte",
    "kind": "CTE (WITH)",
    "title": "Total fine for each member",
    "note": "The WITH part works out the fine for every loan, then the main query adds them up. Uses our function fn_fine.",
    "sql": "with loan_fines as (\n  select member_id, fn_fine(due_date, return_date) as fine\n  from loans\n)\nselect m.full_name, sum(f.fine) as total_fine_rs\nfrom members m\njoin loan_fines f on f.member_id = m.member_id\ngroup by m.member_id, m.full_name\nhaving sum(f.fine) > 0\norder by total_fine_rs desc;"
  },
  {
    "id": "r13_recursive_cte",
    "kind": "RECURSIVE CTE",
    "title": "Staff hierarchy levels",
    "note": "Starts at the head, then keeps joining to find the people under each level.",
    "sql": "with recursive tree as (\n  select staff_id, full_name, 1 as level, full_name as chain\n  from staff\n  where supervisor_id is null\n  union all\n  select s.staff_id, s.full_name, t.level + 1, t.chain || ' > ' || s.full_name\n  from staff s\n  join tree t on t.staff_id = s.supervisor_id\n)\nselect level, full_name, chain\nfrom tree\norder by chain;"
  }
];
