-- FILE 6 of 6: sample data for testing only. All names and loans are invented.
-- Loan dates are relative to today, so there are always some active and overdue loans.

truncate loans, book_authors, books, authors, categories, members, member_accounts, staff restart identity cascade;

insert into categories (name) values
 ('Database'), ('Computer Science'), ('Programming'), ('Fiction'),
 ('Science'), ('History'), ('Poetry');                         -- Poetry has no books on purpose

insert into authors (name, country) values
 ('Abraham Silberschatz','USA'),   -- 1
 ('Henry F. Korth','USA'),         -- 2
 ('S. Sudarshan','India'),         -- 3
 ('Ramez Elmasri','USA'),          -- 4
 ('Shamkant Navathe','USA'),       -- 5
 ('Robert C. Martin','USA'),       -- 6
 ('Thomas H. Cormen','USA'),       -- 7
 ('Charles E. Leiserson','USA'),   -- 8
 ('Ronald L. Rivest','USA'),       -- 9
 ('Clifford Stein','USA'),         -- 10
 ('Peter Baer Galvin','USA'),      -- 11
 ('Greg Gagne','USA'),             -- 12
 ('Jane Austen','England'),        -- 13
 ('George Orwell','England'),      -- 14
 ('Paulo Coelho','Brazil'),        -- 15
 ('Bano Qudsia','Pakistan'),       -- 16
 ('Stephen Hawking','England'),    -- 17
 ('Yuval Noah Harari','Israel'),   -- 18
 ('Daniel Kahneman','Israel'),     -- 19
 ('Allama Iqbal','Pakistan');      -- 20 has no book here on purpose

insert into books (title, published_year, category_id, total_copies, available_copies) values
 ('Database System Concepts',        2019, 1, 4, 4),   -- 1
 ('Fundamentals of Database Systems',2015, 1, 3, 3),   -- 2
 ('Clean Code',                      2008, 3, 3, 3),   -- 3
 ('Introduction to Algorithms',      2022, 2, 3, 3),   -- 4
 ('Operating System Concepts',       2018, 2, 2, 2),   -- 5
 ('Pride and Prejudice',             1813, 4, 2, 2),   -- 6
 ('Nineteen Eighty-Four',            1949, 4, 3, 3),   -- 7
 ('Animal Farm',                     1945, 4, 2, 2),   -- 8
 ('The Alchemist',                   1988, 4, 3, 3),   -- 9
 ('Raja Gidh',                       1981, 4, 1, 1),   -- 10
 ('A Brief History of Time',         1988, 5, 2, 2),   -- 11
 ('Sapiens',                         2011, 6, 3, 3),   -- 12
 ('Thinking, Fast and Slow',         2011, null, 2, 2);-- 13 has no category on purpose

insert into book_authors (book_id, author_id) values
 (1,1),(1,2),(1,3), (2,4),(2,5), (3,6), (4,7),(4,8),(4,9),(4,10),
 (5,1),(5,11),(5,12), (6,13), (7,14), (8,14), (9,15), (10,16),
 (11,17), (12,18), (13,19);

insert into members (full_name, email, city, joined_on) values
 ('Ayesha Khan',   'ayesha@example.com', 'Lahore',    fn_today() - 400),
 ('Ali Raza',      'ali@example.com',    'Lahore',    fn_today() - 320),
 ('Fatima Noor',   'fatima@example.com', 'Karachi',   fn_today() - 250),
 ('Hassan Ahmed',  'hassan@example.com', 'Islamabad', fn_today() - 200),
 ('Zainab Malik',  'zainab@example.com', 'Lahore',    fn_today() - 150),
 ('Omar Farooq',   'omar@example.com',   'Karachi',   fn_today() - 120),
 ('Maryam Iqbal',  'maryam@example.com', 'Islamabad', fn_today() - 90),
 ('Danish Ali',    'danish@example.com', 'Lahore',    fn_today() - 60),
 ('Hira Shah',     'hira@example.com',   'Karachi',   fn_today() - 20),  -- never borrowed
 ('Saad Mehmood',  'saad@example.com',   'Lahore',    fn_today() - 5);   -- never borrowed

insert into members (full_name, email, city, joined_on) values
 ('Usman Tariq', 'usman.tariq@example.com', 'Lahore', fn_today() - 265),
 ('Sara Javed', 'sara.javed@example.com', 'Lahore', fn_today() - 302),
 ('Bilal Ahmed', 'bilal.ahmed@example.com', 'Lahore', fn_today() - 137),
 ('Noor Fatima', 'noor.fatima@example.com', 'Lahore', fn_today() - 287),
 ('Hamza Sheikh', 'hamza.sheikh@example.com', 'Lahore', fn_today() - 359),
 ('Iqra Aslam', 'iqra.aslam@example.com', 'Lahore', fn_today() - 119),
 ('Fahad Mustafa', 'fahad.mustafa@example.com', 'Islamabad', fn_today() - 322),
 ('Mahnoor Ali', 'mahnoor.ali@example.com', 'Lahore', fn_today() - 135),
 ('Zain Abbas', 'zain.abbas@example.com', 'Islamabad', fn_today() - 146),
 ('Laiba Hassan', 'laiba.hassan@example.com', 'Lahore', fn_today() - 130),
 ('Ahmed Nawaz', 'ahmed.nawaz@example.com', 'Lahore', fn_today() - 214),
 ('Sana Yousaf', 'sana.yousaf@example.com', 'Lahore', fn_today() - 303),
 ('Talha Mahmood', 'talha.mahmood@example.com', 'Lahore', fn_today() - 213),
 ('Rabia Anwar', 'rabia.anwar@example.com', 'Lahore', fn_today() - 385),
 ('Arslan Butt', 'arslan.butt@example.com', 'Islamabad', fn_today() - 248),
 ('Aiman Siddiqui', 'aiman.siddiqui@example.com', 'Lahore', fn_today() - 173),
 ('Junaid Akram', 'junaid.akram@example.com', 'Lahore', fn_today() - 257),
 ('Kiran Baig', 'kiran.baig@example.com', 'Lahore', fn_today() - 152),
 ('Shahzaib Khan', 'shahzaib.khan@example.com', 'Lahore', fn_today() - 290),
 ('Mehwish Riaz', 'mehwish.riaz@example.com', 'Lahore', fn_today() - 380),
 ('Waqas Iqbal', 'waqas.iqbal@example.com', 'Lahore', fn_today() - 388),
 ('Nimra Shahid', 'nimra.shahid@example.com', 'Islamabad', fn_today() - 205),
 ('Adeel Chaudhry', 'adeel.chaudhry@example.com', 'Islamabad', fn_today() - 372),
 ('Hafsa Qureshi', 'hafsa.qureshi@example.com', 'Islamabad', fn_today() - 260),
 ('Kamran Latif', 'kamran.latif@example.com', 'Karachi', fn_today() - 332),
 ('Anum Rafiq', 'anum.rafiq@example.com', 'Lahore', fn_today() - 253),
 ('Asad Ullah', 'asad.ullah@example.com', 'Lahore', fn_today() - 192),
 ('Bushra Naveed', 'bushra.naveed@example.com', 'Karachi', fn_today() - 141),
 ('Fahim Rehman', 'fahim.rehman@example.com', 'Islamabad', fn_today() - 368),
 ('Sidra Imran', 'sidra.imran@example.com', 'Islamabad', fn_today() - 275),
 ('Haris Waheed', 'haris.waheed@example.com', 'Lahore', fn_today() - 247),
 ('Momina Zafar', 'momina.zafar@example.com', 'Islamabad', fn_today() - 160),
 ('Rehan Aziz', 'rehan.aziz@example.com', 'Karachi', fn_today() - 184),
 ('Eman Khalid', 'eman.khalid@example.com', 'Islamabad', fn_today() - 177),
 ('Salman Haider', 'salman.haider@example.com', 'Lahore', fn_today() - 315),
 ('Amna Sohail', 'amna.sohail@example.com', 'Karachi', fn_today() - 139),
 ('Yasir Mehdi', 'yasir.mehdi@example.com', 'Karachi', fn_today() - 26),
 ('Komal Nasir', 'komal.nasir@example.com', 'Islamabad', fn_today() - 36),
 ('Ammar Rashid', 'ammar.rashid@example.com', 'Lahore', fn_today() - 9),
 ('Zoya Kamal', 'zoya.kamal@example.com', 'Islamabad', fn_today() - 22);

insert into staff (full_name, job_title, supervisor_id) values ('Nadia Hussain','Head Librarian', null);
insert into staff (full_name, job_title, supervisor_id) values ('Bilal Sheikh','Senior Librarian', 1);
insert into staff (full_name, job_title, supervisor_id) values ('Sana Tariq','Librarian', 2);
insert into staff (full_name, job_title, supervisor_id) values ('Hamza Yousaf','Librarian', 2);
insert into staff (full_name, job_title, supervisor_id) values ('Usman Javed','Intern', 3);

-- Returned loans (some on time, some late) and open loans (some overdue)
insert into loans (book_id, member_id, staff_id, loan_date, due_date, return_date) values
 (1, 1, 2, fn_today() - 90, fn_today() - 76, fn_today() - 80),
 (7, 2, 3, fn_today() - 85, fn_today() - 71, fn_today() - 66),
 (3, 3, 3, fn_today() - 70, fn_today() - 56, fn_today() - 57),
 (12,4, 4, fn_today() - 60, fn_today() - 46, fn_today() - 40),
 (9, 5, 4, fn_today() - 55, fn_today() - 41, fn_today() - 42),
 (1, 6, 2, fn_today() - 50, fn_today() - 36, fn_today() - 36),
 (4, 1, 5, fn_today() - 45, fn_today() - 31, fn_today() - 33),
 (7, 7, 3, fn_today() - 40, fn_today() - 26, fn_today() - 20),
 (1, 2, 4, fn_today() - 35, fn_today() - 21, null),
 (10,3, 3, fn_today() - 30, fn_today() - 16, null),
 (3, 4, 5, fn_today() - 25, fn_today() - 11, fn_today() - 12),
 (12,1, 2, fn_today() - 18, fn_today() - 4,  null),
 (2, 5, 3, fn_today() - 10, fn_today() + 4,  null),
 (1, 1, 4, fn_today() - 8,  fn_today() + 6,  null),
 (7, 6, 5, fn_today() - 6,  fn_today() + 8,  null),
 (4, 7, 2, fn_today() - 4,  fn_today() + 10, null),
 (9, 8, 3, fn_today() - 2,  fn_today() + 12, null),
 (5, 2, 4, fn_today() - 1,  fn_today() + 13, null);

-- Older borrowing history of members 11 to 46 (all returned)
insert into loans (book_id, member_id, staff_id, loan_date, due_date, return_date) values
 (8, 39, 5, fn_today() - 350, fn_today() - 336, fn_today() - 343),
 (1, 33, 5, fn_today() - 347, fn_today() - 333, fn_today() - 341),
 (9, 35, 1, fn_today() - 295, fn_today() - 281, fn_today() - 288),
 (12, 31, 5, fn_today() - 293, fn_today() - 279, fn_today() - 290),
 (3, 22, 3, fn_today() - 289, fn_today() - 275, fn_today() - 283),
 (4, 30, 2, fn_today() - 285, fn_today() - 271, fn_today() - 271),
 (4, 39, 5, fn_today() - 282, fn_today() - 268, fn_today() - 271),
 (12, 15, 4, fn_today() - 278, fn_today() - 264, fn_today() - 274),
 (13, 35, 2, fn_today() - 272, fn_today() - 258, fn_today() - 259),
 (5, 33, 5, fn_today() - 271, fn_today() - 257, fn_today() - 261),
 (10, 29, 2, fn_today() - 257, fn_today() - 243, fn_today() - 243),
 (1, 14, 5, fn_today() - 240, fn_today() - 226, fn_today() - 232),
 (12, 33, 4, fn_today() - 235, fn_today() - 221, fn_today() - 216),
 (6, 35, 3, fn_today() - 230, fn_today() - 216, fn_today() - 221),
 (4, 36, 2, fn_today() - 230, fn_today() - 216, fn_today() - 213),
 (10, 36, 2, fn_today() - 222, fn_today() - 208, fn_today() - 213),
 (7, 17, 1, fn_today() - 219, fn_today() - 205, fn_today() - 204),
 (13, 15, 4, fn_today() - 217, fn_today() - 203, fn_today() - 200),
 (1, 36, 5, fn_today() - 212, fn_today() - 198, fn_today() - 206),
 (9, 14, 2, fn_today() - 204, fn_today() - 190, fn_today() - 191),
 (9, 33, 3, fn_today() - 202, fn_today() - 188, fn_today() - 194),
 (4, 40, 3, fn_today() - 191, fn_today() - 177, fn_today() - 174),
 (3, 37, 2, fn_today() - 185, fn_today() - 171, fn_today() - 175),
 (5, 32, 3, fn_today() - 179, fn_today() - 165, fn_today() - 174),
 (4, 23, 2, fn_today() - 172, fn_today() - 158, fn_today() - 157),
 (13, 39, 3, fn_today() - 158, fn_today() - 144, fn_today() - 140),
 (8, 36, 1, fn_today() - 158, fn_today() - 144, fn_today() - 155),
 (9, 21, 5, fn_today() - 151, fn_today() - 137, fn_today() - 133),
 (11, 24, 5, fn_today() - 144, fn_today() - 130, fn_today() - 130),
 (6, 19, 5, fn_today() - 138, fn_today() - 124, fn_today() - 132),
 (4, 43, 4, fn_today() - 138, fn_today() - 124, fn_today() - 135),
 (6, 25, 1, fn_today() - 136, fn_today() - 122, fn_today() - 130),
 (4, 42, 3, fn_today() - 135, fn_today() - 121, fn_today() - 126),
 (11, 12, 4, fn_today() - 134, fn_today() - 120, fn_today() - 131),
 (8, 26, 4, fn_today() - 134, fn_today() - 120, fn_today() - 116),
 (5, 46, 4, fn_today() - 128, fn_today() - 114, fn_today() - 121),
 (7, 18, 2, fn_today() - 120, fn_today() - 106, fn_today() - 101),
 (7, 45, 2, fn_today() - 117, fn_today() - 103, fn_today() - 99),
 (7, 46, 1, fn_today() - 116, fn_today() - 102, fn_today() - 103),
 (8, 20, 4, fn_today() - 105, fn_today() - 91, fn_today() - 102),
 (11, 44, 1, fn_today() - 103, fn_today() - 89, fn_today() - 98),
 (13, 16, 4, fn_today() - 102, fn_today() - 88, fn_today() - 82),
 (12, 28, 4, fn_today() - 102, fn_today() - 88, fn_today() - 91),
 (1, 25, 4, fn_today() - 101, fn_today() - 87, fn_today() - 81),
 (8, 42, 5, fn_today() - 98, fn_today() - 84, fn_today() - 79),
 (12, 29, 1, fn_today() - 97, fn_today() - 83, fn_today() - 78),
 (8, 18, 1, fn_today() - 96, fn_today() - 82, fn_today() - 81),
 (1, 24, 2, fn_today() - 91, fn_today() - 77, fn_today() - 83),
 (12, 12, 2, fn_today() - 86, fn_today() - 72, fn_today() - 70),
 (6, 21, 4, fn_today() - 81, fn_today() - 67, fn_today() - 61),
 (1, 26, 3, fn_today() - 78, fn_today() - 64, fn_today() - 69),
 (8, 29, 1, fn_today() - 76, fn_today() - 62, fn_today() - 56),
 (7, 37, 5, fn_today() - 73, fn_today() - 59, fn_today() - 64),
 (13, 34, 5, fn_today() - 72, fn_today() - 58, fn_today() - 52),
 (2, 19, 1, fn_today() - 69, fn_today() - 55, fn_today() - 57),
 (8, 38, 1, fn_today() - 60, fn_today() - 46, fn_today() - 57),
 (2, 11, 2, fn_today() - 60, fn_today() - 46, fn_today() - 53),
 (12, 14, 2, fn_today() - 58, fn_today() - 44, fn_today() - 50),
 (9, 42, 5, fn_today() - 53, fn_today() - 39, fn_today() - 34),
 (1, 21, 5, fn_today() - 41, fn_today() - 27, fn_today() - 38),
 (9, 16, 4, fn_today() - 40, fn_today() - 26, fn_today() - 29),
 (4, 28, 4, fn_today() - 39, fn_today() - 25, fn_today() - 24),
 (5, 27, 1, fn_today() - 36, fn_today() - 22, fn_today() - 29),
 (6, 41, 1, fn_today() - 35, fn_today() - 21, fn_today() - 25),
 (13, 38, 2, fn_today() - 34, fn_today() - 20, fn_today() - 20),
 (6, 28, 4, fn_today() - 33, fn_today() - 19, fn_today() - 23),
 (4, 19, 4, fn_today() - 32, fn_today() - 18, fn_today() - 23),
 (7, 46, 4, fn_today() - 30, fn_today() - 16, fn_today() - 15),
 (4, 40, 2, fn_today() - 29, fn_today() - 15, fn_today() - 18),
 (3, 30, 5, fn_today() - 29, fn_today() - 15, fn_today() - 22),
 (3, 20, 5, fn_today() - 29, fn_today() - 15, fn_today() - 16),
 (5, 13, 4, fn_today() - 15, fn_today() - 1, fn_today() - 8);

-- start the history empty, so it only shows real changes
truncate audit.activity_log restart identity;
