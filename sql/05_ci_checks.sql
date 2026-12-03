-- CI шалгалт: хүлээгдэж буй үр дүнгээс зөрвөл алдаа өгч CI-г унагана
USE library;
DROP PROCEDURE IF EXISTS ci_check;
DELIMITER //
CREATE PROCEDURE ci_check()
BEGIN
  IF (SELECT COUNT(*) FROM information_schema.tables
       WHERE table_schema = 'library' AND table_type = 'BASE TABLE') <> 9 THEN
     SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Хүснэгтийн тоо 9 биш'; END IF;
  IF (SELECT available_qty FROM book WHERE book_id = 4) <> 0 THEN
     SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Trigger: нөөц буруу хасагдсан'; END IF;
  IF (SELECT COUNT(*) FROM fine) <> 3 THEN
     SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Trigger: торгуулийн тоо 3 биш'; END IF;
  IF (SELECT amount FROM fine WHERE loan_id = 2) <> 3000 THEN
     SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Торгуулийн дүн буруу'; END IF;
  SELECT 'Бүх шалгалт амжилттай' AS үр_дүн;
END //
DELIMITER ;
CALL ci_check();
DROP PROCEDURE ci_check;
