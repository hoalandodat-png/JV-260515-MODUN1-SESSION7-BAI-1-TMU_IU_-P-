CREATE SCHEMA MY;

-- Tạo bảng book
CREATE TABLE MY.book (
                      book_id SERIAL PRIMARY KEY,
                      title VARCHAR(255),
                      author VARCHAR(100),
                      genre VARCHAR(50),
                      price DECIMAL(10,2),
                      description TEXT,
                      created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);
SELECT * FROM MY.book;
-- Insert 500.000 bản ghi giả lập vào PostgreSQL
INSERT INTO MY.book (title, author, genre, price, description)
SELECT
    'Book Title ' || gs,
    'Author ' || (gs % 1000),
    CASE
        WHEN gs % 5 = 0 THEN 'Science'
        WHEN gs % 5 = 1 THEN 'History'
        WHEN gs % 5 = 2 THEN 'Technology'
        WHEN gs % 5 = 3 THEN 'Novel'
        ELSE 'Education'
        END,
    ROUND((RANDOM() * 100 + 10)::NUMERIC, 2),
    'Description for book ' || gs
FROM generate_series(1, 500000) AS gs;
INSERT INTO book (title, author, genre, price, description)VALUES
    ('abc', 'Rowling123', 'abc', 13213, 'abc123');

--
EXPLAIN ANALYSE  SELECT * FROM MY.book WHERE author LIKE 'Rowling';
DROP INDEX MY.idx_book_author;
CREATE INDEX idx_book_author ON MY.book(author);
EXPLAIN ANALYSE (SELECT * FROM MY.book WHERE author LIKE 'Rowling')

-- Bước 1: Đo lường tốc độ truy vấn khi CHƯA có Index (Hệ thống sẽ bị ép quét toàn bảng - Seq Scan)
EXPLAIN ANALYSE SELECT * FROM MY.book WHERE genre = 'Science';

-- Bước 2: Dọn dẹp Index cũ nếu có (Thêm IF EXISTS để an toàn, không bị báo lỗi đỏ nếu chưa tạo bao giờ)
DROP INDEX IF EXISTS MY.idx_book_genre;

-- Bước 3: Tạo Index mới có chỉ định rõ thuật toán bằng từ khóa USING
-- Vì thể loại (genre) thường dùng để tìm kiếm chính xác tuyệt đối (dấu =), nên thuật toán btree là "chân ái".
CREATE INDEX idx_book_genre ON MY.book USING btree (genre);

-- Bước 4: Đo lường lại tốc độ sau khi ĐÃ có Index (Lúc này sẽ thấy Index Scan/Bitmap Scan siêu tốc)
EXPLAIN ANALYSE SELECT * FROM MY.book WHERE genre = 'Science';

-- 1. Đo tốc độ trước khi có B-Tree (Sẽ là Seq Scan - Quét toàn bảng)
EXPLAIN ANALYZE SELECT * FROM MY.book WHERE genre = 'History';

-- 2. Tạo chỉ mục B-Tree
DROP INDEX IF EXISTS MY.idx_book_genre;
CREATE INDEX idx_book_genre ON MY.book USING btree (genre);

-- 3. Đo tốc độ sau khi có B-Tree (Sẽ là Index Scan/Bitmap Heap Scan cực nhanh)
EXPLAIN ANALYZE SELECT * FROM MY.book WHERE genre = 'History';

-- Bước 1: Đo lường tốc độ quét Index thông thường (Trước khi Cluster)
EXPLAIN ANALYZE SELECT * FROM book WHERE genre = 'Science';

-- Bước 2: Thực hiện phép thuật "Gom cụm vật lý"
-- Lệnh này sẽ bê toàn bộ dữ liệu của 500.000 cuốn sách trên ổ cứng và sắp xếp lại sát cạnh nhau theo từng Thể loại.
-- (Lưu ý: Quá trình này có thể mất vài giây đến vài chục giây tùy tốc độ ổ cứng của bạn)
CLUSTER book USING idx_book_genre;

-- Bước 3: Đo lường lại hiệu năng (Sau khi Cluster)
EXPLAIN ANALYZE SELECT * FROM book WHERE genre = 'Science';
--- BÀI KHÁ 2
/*
 Yêu cầu:

Tạo một View tên v_order_summary hiển thị:
full_name, total_amount, order_date
(ẩn thông tin email và phone)
Viết truy vấn để xem tất cả dữ liệu từ View
Tạo 1 view lấy về thông tin của tất cả các đơn hàng với điều kiện total_amount ≥ 1 triệu .
 Sau đó bạn hãy cập nhật lại thông tin 1 bản ghi trong view đó nhé .
Tạo một View thứ hai v_monthly_sales thống kê tổng doanh thu mỗi tháng
Thử DROP View và ghi chú sự khác biệt giữa DROP VIEW và DROP MATERIALIZED VIEW trong PostgreSQL
 */
CREATE  TABLE  customers(
    customers_id SERIAL PRIMARY KEY,
    fullname VARCHAR(100) NOT NULL ,
    email VARCHAR(100) NOT NULL UNIQUE ,
    phone VARCHAR(15) NOT NULL UNIQUE
);
CREATE TABLE orders(
    order_id SERIAL PRIMARY KEY ,
    customer_id IN NOT NULL REFERENCES customer(customer_id),
    total_amount DECIMAL(10,2),
    order_date DATE
);
