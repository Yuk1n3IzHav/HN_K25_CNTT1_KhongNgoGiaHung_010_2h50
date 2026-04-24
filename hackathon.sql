-- 1. Tạo CSDL và bảng
CREATE DATABASE IF NOT EXISTS cinema_db;
USE cinema_db;

CREATE TABLE Movies (
	movie_id VARCHAR(5) PRIMARY KEY,
    title VARCHAR(100) UNIQUE NOT NULL,
    duration INT NOT NULL,
    category VARCHAR(50) NOT NULL
);

CREATE TABLE Showtimes (
	show_id VARCHAR(5) PRIMARY KEY,
    movie_id VARCHAR(5) NOT NULL,
    room_name VARCHAR(50) NOT NULL,
    start_time DATETIME NOT NULL,
    ticket_price DECIMAL(10,2) NOT NULL,
    FOREIGN KEY (movie_id) REFERENCES Movies(movie_id)
);

CREATE TABLE Customers (
	customer_id VARCHAR(5) PRIMARY KEY,
    full_name VARCHAR(100) NOT NULL,
    email VARCHAR(100) UNIQUE NOT NULL,
    phone VARCHAR(15) UNIQUE NOT NULL
);

CREATE TABLE Tickets (
	ticket_id INT PRIMARY KEY AUTO_INCREMENT,
    show_id VARCHAR(5) NOT NULL,
    customer_id VARCHAR(5) NOT NULL,
    seat_number VARCHAR(10) NOT NULL,
    status VARCHAR(20) NOT NULL,
    FOREIGN KEY (show_id) REFERENCES Showtimes(show_id),
    FOREIGN KEY (customer_id) REFERENCES Customers(customer_id)
);

-- Thêm ràng buộc duy nhất cho cặp (show_id, seat_number)
ALTER TABLE Tickets
ADD CONSTRAINT only_seat UNIQUE (show_id, seat_number);

-- 2. Thêm dữ liệu mẫu
INSERT INTO Movies VALUES
('M01', 'Avatar 2', 190, 'Hành động'),
('M02', 'Joker', 120, 'Tâm lý'),
('M03', 'Toy Story 4', 100, 'Hoạt hình'),
('M04', 'Interstellar', 169, 'Khoa học');

INSERT INTO Showtimes VALUES
('S01', 'M01', 'Cinema 01', '2025-10-01 19:00:00', 120000.00),
('S02', 'M02', 'Cinema 02', '2025-10-01 20:00:00', 90000.00),
('S03', 'M03', 'Cinema 01', '2025-10-02 09:00:00', 80000.00),
('S04', 'M04', 'Cinema 03', '2025-10-02 14:00:00', 150000.00);

INSERT INTO Customers VALUES
('C01', 'Nguyễn Văn An', 'an.nv@gmail.com', '0911111111'),
('C02', 'Nguyễn Thị Mai', 'mai.nt@gmail.com', '0922222222'),
('C03', 'Trần Quang Hải', 'hai.tq@gmail.com', '0933333333');

INSERT INTO Tickets (show_id, customer_id, seat_number, status) VALUES
('S01', 'C01', 'A01', 'Booked'),
('S02', 'C02', 'B05', 'Booked'),
('S01', 'C03', 'A02', 'Cancelled'),
('S04', 'C01', 'C10', 'Booked'),
('S03', 'C02', 'D01', 'Booked');

-- 3. Cập nhật giá
UPDATE Showtimes
SET ticket_price = ticket_price * 1.1
WHERE show_id = 'S01';

-- 4. Cập nhật sđt
UPDATE Customers
SET phone = '0988888888'
WHERE full_name = 'Nguyễn Văn An';

-- 5. Xoá trạng thái Cancelled
DELETE 
FROM Tickets
WHERE status = 'Cancelled';

-- 6. Truy vấn duration trên 120p
SELECT * 
FROM Movies
WHERE duration > 120;

-- 7. Truy vấn khách hàng có tên Mai
SELECT full_name, email 
FROM Customers 
WHERE full_name LIKE '%Mai%';

-- 8. Truy vấn theo thời gian giảm dần
SELECT show_id, room_name, start_time 
FROM Showtimes
ORDER BY start_time DESC;

-- 9. Truy vấn 3 giá vé cao nhất
SELECT * FROM Showtimes
ORDER BY ticket_price DESC
LIMIT 3;

-- 10. Truy vấn limit, offset
SELECT title, duration FROM Movies
LIMIT 2 OFFSET 1;

-- 11. Truy vấn các vé đã được đặt
SELECT t.ticket_id, c.full_name, m.title, t.seat_number 
FROM Tickets t
JOIN Customers c
	ON t.customer_id = c.customer_id
JOIN Showtimes s
	ON t.show_id = s.show_id
JOIN Movies m
	ON s.movie_id = m.movie_id
WHERE status = 'Booked';

-- 12. Truy vấn phim
SELECT m.*, s.start_time 
FROM Movies m
JOIN Showtimes s
	ON m.movie_id = s.movie_id;

-- 13. Truy vấn tổng số vé
SELECT status, COUNT(*) AS Total_Tickets 
FROM Tickets
GROUP BY status;

-- 14. Truy vấn khách đặt từ 2 vé trở lên
SELECT c.full_name, COUNT(*) 
FROM Tickets t
JOIN Customers c
	ON t.customer_id = c.customer_id
GROUP BY c.customer_id;

-- 15. Truy vấn giá thấp hơn giá trung bình
SELECT show_id, room_name, ticket_price 
FROM Showtimes
WHERE ticket_price < 
	( SELECT AVG(ticket_price) 
		FROM Showtimes);

-- 16. Truy vấn khách hàng từng mua vé Avatar 2
SELECT full_name, phone FROM Tickets t
JOIN Customers c
ON c.customer_id = t.customer_id
WHERE t.show_id = 
	(SELECT s.show_id
		FROM Showtimes s
        JOIN Movies m
			ON s.movie_id = m.movie_id
		WHERE m.title = 'Avatar 2');