-- FILE 2 of 3: dummy data. Run after file 1.
-- 50 members, 5 staff and 90 loans, all invented. Loan dates are relative to today,
-- so there are always some active and some overdue loans.

truncate loans, book_authors, books, authors, categories, members, staff restart identity cascade;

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
 ('Ayesha Khan',   'ayesha@example.com', 'Lahore',    current_date - 400),
 ('Ali Raza',      'ali@example.com',    'Lahore',    current_date - 320),
 ('Fatima Noor',   'fatima@example.com', 'Karachi',   current_date - 250),
 ('Hassan Ahmed',  'hassan@example.com', 'Islamabad', current_date - 200),
 ('Zainab Malik',  'zainab@example.com', 'Lahore',    current_date - 150),
 ('Omar Farooq',   'omar@example.com',   'Karachi',   current_date - 120),
 ('Maryam Iqbal',  'maryam@example.com', 'Islamabad', current_date - 90),
 ('Danish Ali',    'danish@example.com', 'Lahore',    current_date - 60),
 ('Hira Shah',     'hira@example.com',   'Karachi',   current_date - 20),  -- never borrowed
 ('Saad Mehmood',  'saad@example.com',   'Lahore',    current_date - 5);   -- never borrowed

insert into members (full_name, email, city, joined_on) values
 ('Usman Tariq', 'usman.tariq@example.com', 'Lahore', current_date - 265),
 ('Sara Javed', 'sara.javed@example.com', 'Lahore', current_date - 302),
 ('Bilal Ahmed', 'bilal.ahmed@example.com', 'Lahore', current_date - 137),
 ('Noor Fatima', 'noor.fatima@example.com', 'Lahore', current_date - 287),
 ('Hamza Sheikh', 'hamza.sheikh@example.com', 'Lahore', current_date - 359),
 ('Iqra Aslam', 'iqra.aslam@example.com', 'Lahore', current_date - 119),
 ('Fahad Mustafa', 'fahad.mustafa@example.com', 'Islamabad', current_date - 322),
 ('Mahnoor Ali', 'mahnoor.ali@example.com', 'Lahore', current_date - 135),
 ('Zain Abbas', 'zain.abbas@example.com', 'Islamabad', current_date - 146),
 ('Laiba Hassan', 'laiba.hassan@example.com', 'Lahore', current_date - 130),
 ('Ahmed Nawaz', 'ahmed.nawaz@example.com', 'Lahore', current_date - 214),
 ('Sana Yousaf', 'sana.yousaf@example.com', 'Lahore', current_date - 303),
 ('Talha Mahmood', 'talha.mahmood@example.com', 'Lahore', current_date - 213),
 ('Rabia Anwar', 'rabia.anwar@example.com', 'Lahore', current_date - 385),
 ('Arslan Butt', 'arslan.butt@example.com', 'Islamabad', current_date - 248),
 ('Aiman Siddiqui', 'aiman.siddiqui@example.com', 'Lahore', current_date - 173),
 ('Junaid Akram', 'junaid.akram@example.com', 'Lahore', current_date - 257),
 ('Kiran Baig', 'kiran.baig@example.com', 'Lahore', current_date - 152),
 ('Shahzaib Khan', 'shahzaib.khan@example.com', 'Lahore', current_date - 290),
 ('Mehwish Riaz', 'mehwish.riaz@example.com', 'Lahore', current_date - 380),
 ('Waqas Iqbal', 'waqas.iqbal@example.com', 'Lahore', current_date - 388),
 ('Nimra Shahid', 'nimra.shahid@example.com', 'Islamabad', current_date - 205),
 ('Adeel Chaudhry', 'adeel.chaudhry@example.com', 'Islamabad', current_date - 372),
 ('Hafsa Qureshi', 'hafsa.qureshi@example.com', 'Islamabad', current_date - 260),
 ('Kamran Latif', 'kamran.latif@example.com', 'Karachi', current_date - 332),
 ('Anum Rafiq', 'anum.rafiq@example.com', 'Lahore', current_date - 253),
 ('Asad Ullah', 'asad.ullah@example.com', 'Lahore', current_date - 192),
 ('Bushra Naveed', 'bushra.naveed@example.com', 'Karachi', current_date - 141),
 ('Fahim Rehman', 'fahim.rehman@example.com', 'Islamabad', current_date - 368),
 ('Sidra Imran', 'sidra.imran@example.com', 'Islamabad', current_date - 275),
 ('Haris Waheed', 'haris.waheed@example.com', 'Lahore', current_date - 247),
 ('Momina Zafar', 'momina.zafar@example.com', 'Islamabad', current_date - 160),
 ('Rehan Aziz', 'rehan.aziz@example.com', 'Karachi', current_date - 184),
 ('Eman Khalid', 'eman.khalid@example.com', 'Islamabad', current_date - 177),
 ('Salman Haider', 'salman.haider@example.com', 'Lahore', current_date - 315),
 ('Amna Sohail', 'amna.sohail@example.com', 'Karachi', current_date - 139),
 ('Yasir Mehdi', 'yasir.mehdi@example.com', 'Karachi', current_date - 26),
 ('Komal Nasir', 'komal.nasir@example.com', 'Islamabad', current_date - 36),
 ('Ammar Rashid', 'ammar.rashid@example.com', 'Lahore', current_date - 9),
 ('Zoya Kamal', 'zoya.kamal@example.com', 'Islamabad', current_date - 22);

insert into staff (full_name, job_title, supervisor_id) values ('Nadia Hussain','Head Librarian', null);
insert into staff (full_name, job_title, supervisor_id) values ('Bilal Sheikh','Senior Librarian', 1);
insert into staff (full_name, job_title, supervisor_id) values ('Sana Tariq','Librarian', 2);
insert into staff (full_name, job_title, supervisor_id) values ('Hamza Yousaf','Librarian', 2);
insert into staff (full_name, job_title, supervisor_id) values ('Usman Javed','Intern', 3);

-- Returned loans (some on time, some late) and open loans (some overdue)
insert into loans (book_id, member_id, staff_id, loan_date, due_date, return_date) values
 (1, 1, 2, current_date - 90, current_date - 76, current_date - 80),
 (7, 2, 3, current_date - 85, current_date - 71, current_date - 66),
 (3, 3, 3, current_date - 70, current_date - 56, current_date - 57),
 (12,4, 4, current_date - 60, current_date - 46, current_date - 40),
 (9, 5, 4, current_date - 55, current_date - 41, current_date - 42),
 (1, 6, 2, current_date - 50, current_date - 36, current_date - 36),
 (4, 1, 5, current_date - 45, current_date - 31, current_date - 33),
 (7, 7, 3, current_date - 40, current_date - 26, current_date - 20),
 (1, 2, 4, current_date - 35, current_date - 21, null),
 (10,3, 3, current_date - 30, current_date - 16, null),
 (3, 4, 5, current_date - 25, current_date - 11, current_date - 12),
 (12,1, 2, current_date - 18, current_date - 4,  null),
 (2, 5, 3, current_date - 10, current_date + 4,  null),
 (1, 1, 4, current_date - 8,  current_date + 6,  null),
 (7, 6, 5, current_date - 6,  current_date + 8,  null),
 (4, 7, 2, current_date - 4,  current_date + 10, null),
 (9, 8, 3, current_date - 2,  current_date + 12, null),
 (5, 2, 4, current_date - 1,  current_date + 13, null);

-- Older borrowing history of members 11 to 46 (all returned)
insert into loans (book_id, member_id, staff_id, loan_date, due_date, return_date) values
 (8, 39, 5, current_date - 350, current_date - 336, current_date - 343),
 (1, 33, 5, current_date - 347, current_date - 333, current_date - 341),
 (9, 35, 1, current_date - 295, current_date - 281, current_date - 288),
 (12, 31, 5, current_date - 293, current_date - 279, current_date - 290),
 (3, 22, 3, current_date - 289, current_date - 275, current_date - 283),
 (4, 30, 2, current_date - 285, current_date - 271, current_date - 271),
 (4, 39, 5, current_date - 282, current_date - 268, current_date - 271),
 (12, 15, 4, current_date - 278, current_date - 264, current_date - 274),
 (13, 35, 2, current_date - 272, current_date - 258, current_date - 259),
 (5, 33, 5, current_date - 271, current_date - 257, current_date - 261),
 (10, 29, 2, current_date - 257, current_date - 243, current_date - 243),
 (1, 14, 5, current_date - 240, current_date - 226, current_date - 232),
 (12, 33, 4, current_date - 235, current_date - 221, current_date - 216),
 (6, 35, 3, current_date - 230, current_date - 216, current_date - 221),
 (4, 36, 2, current_date - 230, current_date - 216, current_date - 213),
 (10, 36, 2, current_date - 222, current_date - 208, current_date - 213),
 (7, 17, 1, current_date - 219, current_date - 205, current_date - 204),
 (13, 15, 4, current_date - 217, current_date - 203, current_date - 200),
 (1, 36, 5, current_date - 212, current_date - 198, current_date - 206),
 (9, 14, 2, current_date - 204, current_date - 190, current_date - 191),
 (9, 33, 3, current_date - 202, current_date - 188, current_date - 194),
 (4, 40, 3, current_date - 191, current_date - 177, current_date - 174),
 (3, 37, 2, current_date - 185, current_date - 171, current_date - 175),
 (5, 32, 3, current_date - 179, current_date - 165, current_date - 174),
 (4, 23, 2, current_date - 172, current_date - 158, current_date - 157),
 (13, 39, 3, current_date - 158, current_date - 144, current_date - 140),
 (8, 36, 1, current_date - 158, current_date - 144, current_date - 155),
 (9, 21, 5, current_date - 151, current_date - 137, current_date - 133),
 (11, 24, 5, current_date - 144, current_date - 130, current_date - 130),
 (6, 19, 5, current_date - 138, current_date - 124, current_date - 132),
 (4, 43, 4, current_date - 138, current_date - 124, current_date - 135),
 (6, 25, 1, current_date - 136, current_date - 122, current_date - 130),
 (4, 42, 3, current_date - 135, current_date - 121, current_date - 126),
 (11, 12, 4, current_date - 134, current_date - 120, current_date - 131),
 (8, 26, 4, current_date - 134, current_date - 120, current_date - 116),
 (5, 46, 4, current_date - 128, current_date - 114, current_date - 121),
 (7, 18, 2, current_date - 120, current_date - 106, current_date - 101),
 (7, 45, 2, current_date - 117, current_date - 103, current_date - 99),
 (7, 46, 1, current_date - 116, current_date - 102, current_date - 103),
 (8, 20, 4, current_date - 105, current_date - 91, current_date - 102),
 (11, 44, 1, current_date - 103, current_date - 89, current_date - 98),
 (13, 16, 4, current_date - 102, current_date - 88, current_date - 82),
 (12, 28, 4, current_date - 102, current_date - 88, current_date - 91),
 (1, 25, 4, current_date - 101, current_date - 87, current_date - 81),
 (8, 42, 5, current_date - 98, current_date - 84, current_date - 79),
 (12, 29, 1, current_date - 97, current_date - 83, current_date - 78),
 (8, 18, 1, current_date - 96, current_date - 82, current_date - 81),
 (1, 24, 2, current_date - 91, current_date - 77, current_date - 83),
 (12, 12, 2, current_date - 86, current_date - 72, current_date - 70),
 (6, 21, 4, current_date - 81, current_date - 67, current_date - 61),
 (1, 26, 3, current_date - 78, current_date - 64, current_date - 69),
 (8, 29, 1, current_date - 76, current_date - 62, current_date - 56),
 (7, 37, 5, current_date - 73, current_date - 59, current_date - 64),
 (13, 34, 5, current_date - 72, current_date - 58, current_date - 52),
 (2, 19, 1, current_date - 69, current_date - 55, current_date - 57),
 (8, 38, 1, current_date - 60, current_date - 46, current_date - 57),
 (2, 11, 2, current_date - 60, current_date - 46, current_date - 53),
 (12, 14, 2, current_date - 58, current_date - 44, current_date - 50),
 (9, 42, 5, current_date - 53, current_date - 39, current_date - 34),
 (1, 21, 5, current_date - 41, current_date - 27, current_date - 38),
 (9, 16, 4, current_date - 40, current_date - 26, current_date - 29),
 (4, 28, 4, current_date - 39, current_date - 25, current_date - 24),
 (5, 27, 1, current_date - 36, current_date - 22, current_date - 29),
 (6, 41, 1, current_date - 35, current_date - 21, current_date - 25),
 (13, 38, 2, current_date - 34, current_date - 20, current_date - 20),
 (6, 28, 4, current_date - 33, current_date - 19, current_date - 23),
 (4, 19, 4, current_date - 32, current_date - 18, current_date - 23),
 (7, 46, 4, current_date - 30, current_date - 16, current_date - 15),
 (4, 40, 2, current_date - 29, current_date - 15, current_date - 18),
 (3, 30, 5, current_date - 29, current_date - 15, current_date - 22),
 (3, 20, 5, current_date - 29, current_date - 15, current_date - 16),
 (5, 13, 4, current_date - 15, current_date - 1, current_date - 8);
