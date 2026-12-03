-- =====================================================================
--  Лаборатори 14 · Даалгавар 1 — Жишээ өгөгдөл (хүснэгт бүрт 3–5 мөр)
-- =====================================================================
USE library;

INSERT INTO reader (last_name, first_name, register_no, phone, email, address, registered_at) VALUES
 ('Бат',      'Тэмүүлэн', 'УБ02251234', '99112233', 'temuulen@mail.mn', 'Зуунмод, 2-р баг',   '2026-09-01'),
 ('Дорж',     'Сарнай',   'ТӨ03120987', '88223344', 'sarnai@mail.mn',   'БЗД, 15-р хороо',    '2026-09-03'),
 ('Ганбаатар','Энхжин',   'УБ01300456', '95334455', 'enkhjin@mail.mn',  'СБД, 8-р хороо',     '2026-09-10'),
 ('Мөнх',     'Билгүүн',  'ДА04051122', '86445566', NULL,               'Зуунмод, 5-р баг',   '2026-10-02');

INSERT INTO app_user (username, password_hash, role, reader_id) VALUES
 ('admin',     '$2b$12$K1adminHashExample..................', 'admin',     NULL),
 ('saruul.n',  '$2b$12$L2librarianHashExample..............', 'librarian', NULL),
 ('oyun.b',    '$2b$12$M3librarianHashExample..............', 'librarian', NULL),
 ('temuulen',  '$2b$12$N4readerHashExample.................', 'reader',    1),
 ('sarnai',    '$2b$12$O5readerHashExample.................', 'reader',    2);

INSERT INTO category (name) VALUES
 ('Программчлал'), ('Өгөгдлийн сан'), ('Уран зохиол'), ('Түүх');

INSERT INTO publisher (name, phone) VALUES
 ('Мөнхийн үсэг', '70110011'),
 ('O''Reilly',    NULL),
 ('Адмон',        '70220022');

INSERT INTO author (full_name) VALUES
 ('Д.Нацагдорж'), ('Abraham Silberschatz'), ('Henry F. Korth'),
 ('Eric Matthes'), ('Ч.Далай');

INSERT INTO book (isbn, barcode, title, publisher_id, category_id, pub_year, total_qty, available_qty) VALUES
 ('9780073523323', 'LIB-0001', 'Database System Concepts',  2, 2, 2019, 4, 4),
 ('9781718502703', 'LIB-0002', 'Python Crash Course',       2, 1, 2023, 3, 3),
 ('9789919500123', 'LIB-0003', 'Миний нутаг',               1, 3, 2015, 5, 5),
 ('9789919600456', 'LIB-0004', 'Монголын эзэнт гүрний түүх', 3, 4, 2010, 1, 1);

INSERT INTO book_author VALUES (1,2),(1,3),(2,4),(3,1),(4,5);

-- Зээл: trigger нөөцийг автоматаар хасна
INSERT INTO loan (reader_id, book_id, librarian_id, loan_date, due_date) VALUES
 (1, 1, 2, '2026-11-01', '2026-11-15'),
 (2, 2, 2, '2026-11-05', '2026-11-19'),
 (3, 4, 3, '2026-11-10', '2026-11-24'),
 (1, 3, 3, '2026-11-20', '2026-12-04'),
 (4, 2, 2, '2026-11-25', '2026-12-09');

-- Буцаалт: trigger нөөцөд нэмж, хоцорсон бол торгууль үүсгэнэ
UPDATE loan SET return_date = '2026-11-14' WHERE loan_id = 1;   -- хугацаандаа
UPDATE loan SET return_date = '2026-11-25' WHERE loan_id = 2;   -- 6 хоног хоцорсон
UPDATE loan SET return_date = '2026-11-28' WHERE loan_id = 3;   -- 4 хоног хоцорсон

-- Буцаагдсан номыг өөр уншигч дахин зээлсэн (нөөц 0 болно)
INSERT INTO loan (reader_id, book_id, librarian_id, loan_date, due_date) VALUES
 (2, 4, 3, '2026-11-29', '2026-12-13');

-- Хоцорсон хэвээр буцаагаагүй зээл (Dashboard-ын улаан жагсаалтад гарна)
INSERT INTO loan (reader_id, book_id, librarian_id, loan_date, due_date) VALUES
 (3, 1, 2, '2026-11-12', '2026-11-26');

-- Өмнөх сард 7 хоног хоцорч буцаасан зээл
INSERT INTO loan (reader_id, book_id, librarian_id, loan_date, due_date) VALUES
 (4, 3, 2, '2026-10-20', '2026-11-03');
UPDATE loan SET return_date = '2026-11-10' WHERE loan_id = 8;

-- Нэг торгуулийг төлсөн гэж тэмдэглэх
UPDATE fine SET is_paid = TRUE, paid_at = '2026-11-28' WHERE loan_id = 3;
