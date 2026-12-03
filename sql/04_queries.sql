-- Лаборатори 14 · Үр дүнг шалгах асуулгууд
USE library;
SELECT '=== Хүснэгт бүрийн мөрийн тоо ===' AS гарчиг;
SELECT 'reader' AS хүснэгт, count(*) FROM reader UNION ALL SELECT 'app_user', count(*) FROM app_user
UNION ALL SELECT 'category', count(*) FROM category UNION ALL SELECT 'publisher', count(*) FROM publisher
UNION ALL SELECT 'author', count(*) FROM author UNION ALL SELECT 'book', count(*) FROM book
UNION ALL SELECT 'book_author', count(*) FROM book_author UNION ALL SELECT 'loan', count(*) FROM loan
UNION ALL SELECT 'fine', count(*) FROM fine;
SELECT '=== Номын нөөц (trigger автоматаар тооцсон) ===' AS гарчиг;
SELECT book_id, title, total_qty AS нийт, available_qty AS үлдсэн FROM book ORDER BY book_id;
SELECT '=== Торгууль (хоцорсон буцаалтаас автоматаар үүссэн) ===' AS гарчиг;
SELECT f.loan_id, r.first_name AS уншигч, f.days_overdue AS хоног, f.amount AS дүн, IF(f.is_paid,'тийм','үгүй') AS төлсөн
  FROM fine f JOIN loan l ON l.loan_id = f.loan_id JOIN reader r ON r.reader_id = l.reader_id;
SELECT '=== Хугацаа хэтэрсэн зээл (өнөөдрийн байдлаар) ===' AS гарчиг;
SELECT * FROM v_overdue;
