-- =====================================================================
--  Лаборатори 14 · Даалгавар 1 — FK ба CHECK хязгаарлалтын тест
--  Тест бүр АЛДАА өгөх ёстой. Алдаа гарвал хязгаарлалт ажиллаж байна.
--  Workbench: Query → «Continue on SQL Script Error»-ийг асаагаад ажиллуулна.
-- =====================================================================
USE library;
SELECT '--- Тест 1. FK: байхгүй уншигч (reader_id=99) рүү зээл бичих' AS тест;
INSERT INTO loan (reader_id, book_id, librarian_id, loan_date, due_date)
VALUES (99, 1, 2, '2026-12-01', '2026-12-15');

SELECT '--- Тест 2. FK: зээлтэй уншигчийг устгах' AS тест;
DELETE FROM reader WHERE reader_id = 2;

SELECT '--- Тест 3. CHECK: үлдсэн тоо нийт тооноос их' AS тест;
UPDATE book SET available_qty = 10 WHERE book_id = 3;

SELECT '--- Тест 4. CHECK: буцаах огноо зээлсэн огнооноос өмнө' AS тест;
INSERT INTO loan (reader_id, book_id, librarian_id, loan_date, due_date)
VALUES (2, 1, 2, '2026-12-10', '2026-12-01');

SELECT '--- Тест 5. CHECK: буруу эрх ба буруу утасны дугаар' AS тест;
INSERT INTO app_user (username, password_hash, role) VALUES ('guest', 'x', 'superuser');
INSERT INTO reader (last_name, first_name, register_no, phone) VALUES ('Тест', 'Т', 'УБ00000000', '12AB');

SELECT '--- Тест 6. Бизнесийн дүрэм: нөөцөд байхгүй номыг зээлүүлэх' AS тест;
INSERT INTO loan (reader_id, book_id, librarian_id, loan_date, due_date)
VALUES (2, 4, 2, '2026-12-01', '2026-12-15');   -- book_id=4 нь 1 ширхэг, одоо зээлд байгаа
