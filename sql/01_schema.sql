-- =====================================================================
--  Лаборатори 14 · Даалгавар 1 — Номын сангийн систем
--  MySQL 8.0 · 3NF хүртэл нормчлогдсон схем
-- =====================================================================
DROP DATABASE IF EXISTS library;
CREATE DATABASE library CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci;
USE library;

-- 1. Уншигч
CREATE TABLE reader (
    reader_id      INT          AUTO_INCREMENT PRIMARY KEY,
    last_name      VARCHAR(50)  NOT NULL,
    first_name     VARCHAR(50)  NOT NULL,
    register_no    CHAR(10)     NOT NULL UNIQUE,
    phone          VARCHAR(8)   NOT NULL CHECK (REGEXP_LIKE(phone, '^[0-9]{8}$')),
    email          VARCHAR(100) UNIQUE CHECK (email LIKE '%_@_%._%'),
    address        VARCHAR(200),
    registered_at  DATE         NOT NULL DEFAULT (CURRENT_DATE)
);

-- 2. Системийн хэрэглэгч (Admin, номын санч, уншигч)
CREATE TABLE app_user (
    user_id        INT          AUTO_INCREMENT PRIMARY KEY,
    username       VARCHAR(30)  NOT NULL UNIQUE,
    password_hash  VARCHAR(100) NOT NULL,
    role           VARCHAR(10)  NOT NULL CHECK (role IN ('admin','librarian','reader')),
    reader_id      INT          UNIQUE,
    CONSTRAINT fk_user_reader FOREIGN KEY (reader_id) REFERENCES reader(reader_id),
    CONSTRAINT chk_reader_link CHECK (
        (role = 'reader' AND reader_id IS NOT NULL) OR
        (role <> 'reader' AND reader_id IS NULL))
);

-- 3. Ангилал, хэвлэлийн газар, зохиолч
CREATE TABLE category (
    category_id    INT          AUTO_INCREMENT PRIMARY KEY,
    name           VARCHAR(60)  NOT NULL UNIQUE
);

CREATE TABLE publisher (
    publisher_id   INT          AUTO_INCREMENT PRIMARY KEY,
    name           VARCHAR(100) NOT NULL UNIQUE,
    phone          VARCHAR(8)   CHECK (REGEXP_LIKE(phone, '^[0-9]{8}$'))
);

CREATE TABLE author (
    author_id      INT          AUTO_INCREMENT PRIMARY KEY,
    full_name      VARCHAR(100) NOT NULL
);

-- 4. Ном
CREATE TABLE book (
    book_id        INT          AUTO_INCREMENT PRIMARY KEY,
    isbn           VARCHAR(13)  NOT NULL UNIQUE CHECK (REGEXP_LIKE(isbn, '^[0-9]{10}([0-9]{3})?$')),
    barcode        VARCHAR(20)  NOT NULL UNIQUE,
    title          VARCHAR(200) NOT NULL,
    publisher_id   INT          NOT NULL,
    category_id    INT          NOT NULL,
    pub_year       SMALLINT     CHECK (pub_year BETWEEN 1500 AND 2100),
    total_qty      INT          NOT NULL CHECK (total_qty >= 0),
    available_qty  INT          NOT NULL,
    CONSTRAINT fk_book_publisher FOREIGN KEY (publisher_id) REFERENCES publisher(publisher_id),
    CONSTRAINT fk_book_category  FOREIGN KEY (category_id)  REFERENCES category(category_id),
    CONSTRAINT chk_stock CHECK (available_qty BETWEEN 0 AND total_qty)
);

-- Ном ↔ Зохиолч (олон-олон)
CREATE TABLE book_author (
    book_id        INT NOT NULL,
    author_id      INT NOT NULL,
    PRIMARY KEY (book_id, author_id),
    CONSTRAINT fk_ba_book   FOREIGN KEY (book_id)   REFERENCES book(book_id) ON DELETE CASCADE,
    CONSTRAINT fk_ba_author FOREIGN KEY (author_id) REFERENCES author(author_id)
);

-- 5. Зээл
CREATE TABLE loan (
    loan_id        INT          AUTO_INCREMENT PRIMARY KEY,
    reader_id      INT          NOT NULL,
    book_id        INT          NOT NULL,
    librarian_id   INT          NOT NULL,
    loan_date      DATE         NOT NULL DEFAULT (CURRENT_DATE),
    due_date       DATE         NOT NULL,
    return_date    DATE,
    extend_count   SMALLINT     NOT NULL DEFAULT 0 CHECK (extend_count BETWEEN 0 AND 2),
    CONSTRAINT fk_loan_reader    FOREIGN KEY (reader_id)    REFERENCES reader(reader_id),
    CONSTRAINT fk_loan_book      FOREIGN KEY (book_id)      REFERENCES book(book_id),
    CONSTRAINT fk_loan_librarian FOREIGN KEY (librarian_id) REFERENCES app_user(user_id),
    CONSTRAINT chk_due    CHECK (due_date > loan_date),
    CONSTRAINT chk_return CHECK (return_date IS NULL OR return_date >= loan_date)
);

-- 6. Торгууль (зээл бүрт хамгийн ихдээ нэг)
CREATE TABLE fine (
    fine_id        INT           AUTO_INCREMENT PRIMARY KEY,
    loan_id        INT           NOT NULL UNIQUE,
    days_overdue   INT           NOT NULL CHECK (days_overdue > 0),
    amount         DECIMAL(10,2) NOT NULL CHECK (amount > 0),
    is_paid        BOOLEAN       NOT NULL DEFAULT FALSE,
    paid_at        DATE,
    CONSTRAINT fk_fine_loan FOREIGN KEY (loan_id) REFERENCES loan(loan_id) ON DELETE CASCADE,
    CONSTRAINT chk_paid CHECK ((is_paid AND paid_at IS NOT NULL) OR (NOT is_paid AND paid_at IS NULL))
);

-- Хайлтыг хурдан болгох индексүүд (хайлт < 2 сек)
CREATE INDEX idx_book_title  ON book (title);
CREATE INDEX idx_loan_due    ON loan (return_date, due_date);

-- =====================================================================
--  Бизнесийн дүрэм: нөөц автоматаар хасах / нэмэх, торгууль бодох
-- =====================================================================
DELIMITER //

CREATE TRIGGER trg_loan_issue BEFORE INSERT ON loan
FOR EACH ROW
BEGIN
    IF NEW.return_date IS NULL THEN
        UPDATE book SET available_qty = available_qty - 1
         WHERE book_id = NEW.book_id AND available_qty > 0;
        IF ROW_COUNT() = 0 THEN
            SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Энэ ном нөөцөд алга';
        END IF;
    END IF;
END //

CREATE TRIGGER trg_loan_return AFTER UPDATE ON loan
FOR EACH ROW
BEGIN
    DECLARE late INT;
    IF OLD.return_date IS NULL AND NEW.return_date IS NOT NULL THEN
        UPDATE book SET available_qty = available_qty + 1 WHERE book_id = NEW.book_id;
        SET late = DATEDIFF(NEW.return_date, NEW.due_date);
        IF late > 0 THEN                       -- өдөрт 500₮ торгууль
            INSERT INTO fine (loan_id, days_overdue, amount) VALUES (NEW.loan_id, late, late * 500);
        END IF;
    END IF;
END //

DELIMITER ;

-- Хугацаа хэтэрсэн зээлийн харагдац (Dashboard-ын улаан жагсаалт)
CREATE VIEW v_overdue AS
SELECT l.loan_id, CONCAT(r.last_name, ' ', r.first_name) AS reader, b.title,
       l.due_date, DATEDIFF(CURRENT_DATE, l.due_date) AS days_late
  FROM loan l JOIN reader r ON r.reader_id = l.reader_id
              JOIN book b   ON b.book_id   = l.book_id
 WHERE l.return_date IS NULL AND l.due_date < CURRENT_DATE;
