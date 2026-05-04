CREATE DATABASE cntt6_kscl2;
USE cntt6_kscl2;

CREATE TABLE Books(
	book_id VARCHAR(5) PRIMARY KEY,
    title VARCHAR(150) NOT NULL UNIQUE,
    author VARCHAR(100) NOT NULL,
    category VARCHAR(50) NOT NULL,
    price DECIMAL(10,2) NOT NULL CHECK (price > 0),
    status VARCHAR(20) NOT NULL DEFAULT 'Available'
);
ALTER TABLE Books
ADD  published_year INT;

CREATE TABLE Members(
	member_id VARCHAR(5) PRIMARY KEY,
    full_name VARCHAR(100) NOT NULL,
    email VARCHAR(100) NOT NULL UNIQUE,
    phone VARCHAR(15) NOT NULL,
    membership_type VARCHAR(50) NOT NULL
);

CREATE TABLE Loans(
	loan_id INT AUTO_INCREMENT PRIMARY KEY,
    book_id VARCHAR(5) NOT NULL,
    member_id VARCHAR(5) NOT NULL,
    loan_date DATE NOT NULL,
    return_date DATE,
    FOREIGN KEY (book_id) REFERENCES Books(book_id),
    FOREIGN KEY (member_id) REFERENCES Members(member_id)
);

CREATE TABLE Fines(
	fine_id INT AUTO_INCREMENT PRIMARY KEY,
    loan_id INT NOT NULL,
    fine_amount DECIMAL(10,2) NOT NULL,
    fine_reason VARCHAR(255) NOT NULL,
    FOREIGN KEY (loan_id) REFERENCES Loans(loan_id)
);

INSERT INTO Books VALUES
('B01', 'Đất rừng phương Nam', 'Đoàn Giỏi', 'Tiểu thuyết', 120000.00, 'Available', 2020),
('B02', 'Lập trình Python', 'Nguyễn Anh', 'Công nghệ', 250000.00, 'Borrowed', 2022),
('B03', 'Kỹ thuật lập trình C', 'Lê Nam', 'Công nghệ', 180000.00, 'Available', 2021),
('B04', 'Số đỏ', 'Vũ Trọng Phụng', 'Tiểu thuyết', 85000.00, 'Borrowed', 2019),
('B05', 'Tư duy logic', 'Phạm Minh', 'Kỹ năng', 150000.00, 'Available', 2023);

INSERT INTO Members VALUES
('M01', 'Trần Văn An', 'an.tv@gmail.com', '0912345678', 'Student'),
('M02', 'Nguyễn Thị Bình', 'binh.nt@gmail.com', '0987654321', 'Teacher'),
('M03', 'Nguyễn Minh Hiếu', 'hieu.nm@gmail.com', '0911223344', 'Student'),
('M04', 'Phạm Bảo Ngọc', 'ngoc.pb@gmail.com', '0922334455', 'Guest'),
('M05', 'Lê Hồng Anh', 'anh.lh@gmail.com', '0933445566', 'Student');

INSERT INTO Loans (loan_id, book_id, member_id, loan_date, return_date) VALUES
(1, 'B02', 'M01', '2025-11-10', '2025-11-20'),
(2, 'B04', 'M03', '2025-11-12', NULL),
(3, 'B01', 'M02', '2025-11-15', '2025-11-25'),
(4, 'B02', 'M05', '2025-12-01', NULL),
(5, 'B03', 'M01', '2025-12-05', '2025-12-15'),
(6, 'B05', 'M03', '2025-12-10', NULL);

INSERT INTO Fines (fine_id, loan_id, fine_amount, fine_reason)VALUES
(1, 1, 15000.00, 'Quá hạn 5 ngày'),
(2, 3, 5000.00, 'Làm rách trang sách'),
(3, 5, 20000.00, 'Quá hạn 7 ngày');

-- 1. Cập nhật loại độc giả
UPDATE Members
SET membership_type = 'Teacher'
WHERE member_id = 'M01';

-- 2. Tăng giá sách 5% cho "Công nghệ"
UPDATE Books
SET price = price * 1.05
WHERE category = 'Công nghệ';

-- 3. Xóa phạt < 10000
DELETE FROM Fines
WHERE fine_amount < 10000;

-- 4. Sách trước 2020 -> Lost
UPDATE Books
SET status = 'Lost'
WHERE published_year < 2020;

-- 5. Update return_date cho M01 chưa trả
UPDATE Loans
SET return_date = CURDATE()
WHERE member_id = 'M01' AND return_date IS NULL;

-- Phần 3.  
-- Cơ bản 
-- 1. Liệt kê tất cả sách có giá từ 100,000 đến 500,000.
SELECT book_id, title, author, category, price, status
FROM Books
WHERE price BETWEEN 100000 AND 500000;

-- 2. Lấy thông tin full_name, email của độc giả có họ 'Nguyễn'.
SELECT full_name, email
FROM Members
WHERE full_name LIKE 'Nguyễn%';

-- 3. Hiển thị danh sách sách gồm title, author, sắp xếp theo price giảm dần
SELECT title, author
FROM Books
ORDER BY price DESC;

-- 4.Lấy ra 3 cuốn sách mới nhất
SELECT book_id, title, author, category, price, status
FROM Books
ORDER BY published_year DESC
LIMIT 3;

-- 5.Hiển thị thông tin mượn sách
SELECT loan_id, book_id, member_id, loan_date, return_date
FROM Loans
WHERE MONTH(loan_date) = 11 AND YEAR(loan_date) = 2025;

-- 6. Hiển thị danh sách các cuốn sách có tên bắt đầu bằng chữ 'L' hoặc kết thúc bằng chữ 'n'.
SELECT book_id, title, author, category, price, status
FROM Books
WHERE title LIKE 'L%' OR title LIKE '%n';

-- 7.Lấy thông tin các đơn mượn sách có ngày mượn (loan_date)
SELECT loan_id, book_id, member_id, loan_date, return_date
FROM Loans
WHERE loan_date BETWEEN '2025-11-01' AND '2025-12-15';

-- 8. 
SELECT member_id, full_name, phone
FROM Members
ORDER BY full_name ASC;

-- Nâng cao
-- 1. Hiển thị loan_id, full_name, title, loan_date của các độc giả loại 'Student'.
SELECT l.loan_id, m.full_name, b.title, l.loan_date
FROM Loans l
INNER JOIN Members m 
	ON l.member_id = m.member_id
INNER JOIN Books b 
	ON l.book_id = b.book_id
WHERE m.membership_type = 'Student';

-- 2.Thống kê mỗi thể loại (category) có bao nhiêu cuốn sách
SELECT category, COUNT(*) AS total_books
FROM Books
GROUP BY category;

-- 3.Liệt kê danh sách độc giả và tổng số lần họ đã mượn sách. Hiển thị cả người chưa mượn lần nào.
SELECT m.member_id, m.full_name, COUNT(l.loan_id) AS total_loans
FROM Members m
LEFT JOIN Loans l 
	ON m.member_id = l.member_id
GROUP BY m.member_id, m.full_name;

-- 5.Tính tổng số tiền phạt mà mỗi độc giả phải trả 
SELECT m.full_name, SUM(f.fine_amount) AS total_fine
FROM Members m
INNER JOIN Loans l 
	ON m.member_id = l.member_id
INNER JOIN Fines f 
	ON l.loan_id = f.loan_id
GROUP BY m.full_name;

-- 7.Tìm độc giả đã mượn cuốn sách có giá cao nhất trong thư viện
SELECT m.full_name, b.title, b.price
FROM Loans l
JOIN Members m 
	ON l.member_id = m.member_id
JOIN Books b 
	ON l.book_id = b.book_id
WHERE b.price = (
	SELECT MAX(price) 
    FROM Books
);
