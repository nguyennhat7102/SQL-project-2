# Library Management System using SQL - Project P2

## Project Overview

**Project Title**: Library Management System  
**Level**: Intermediate  
**Database**: `library`

Hệ thống quản lý thư viện được xây dựng bằng SQL, bao gồm thiết kế cơ sở dữ liệu, các thao tác CRUD, và các truy vấn SQL nâng cao. Dự án này giới thiệu kỹ năng quản lý dữ liệu và phân tích dữ liệu trong hệ thống thư viện.

## Mục tiêu

1. **Thiết lập cơ sở dữ liệu**: Tạo và quản lý các bảng (branch, employees, members, books, issued_status, return_status)
2. **Thao tác CRUD**: Thực hiện các phép Insert, Update, Delete, Select trên dữ liệu
3. **Phân tích dữ liệu**: Viết các truy vấn phức tạp để phân tích hoạt động thư viện
4. **Thao tác SQL nâng cao**: Sử dụng CTE, GROUP BY, JOIN để giải quyết các vấn đề thực tế

## Cấu trúc Dự án

### 1. Thiết lập Cơ sở dữ liệu

#### Các bảng chính:

**Branch (Chi nhánh)**
```sql
CREATE TABLE branch
(
    branch_id VARCHAR(10) PRIMARY KEY,
    manager_id VARCHAR(10),
    branch_address VARCHAR(30),
    contact_no VARCHAR(15)
);
```
Lưu trữ thông tin các chi nhánh thư viện.

**Employees (Nhân viên)**
```sql
CREATE TABLE employees
(
    emp_id VARCHAR(10) PRIMARY KEY,
    emp_name VARCHAR(30),
    position VARCHAR(30),
    salary DECIMAL(10,2),
    branch_id VARCHAR(10),
    FOREIGN KEY (branch_id) REFERENCES branch(branch_id)
);
```
Quản lý thông tin nhân viên tại các chi nhánh.

**Members (Thành viên)**
```sql
CREATE TABLE members
(
    member_id VARCHAR(10) PRIMARY KEY,
    member_name VARCHAR(30),
    member_address VARCHAR(30),
    reg_date DATE
);
```
Lưu thông tin thành viên thư viện.

**Books (Sách)**
```sql
CREATE TABLE books
(
    isbn VARCHAR(50) PRIMARY KEY,
    book_title VARCHAR(80),
    category VARCHAR(30),
    rental_price DECIMAL(10,2),
    status VARCHAR(10),
    author VARCHAR(30),
    publisher VARCHAR(30)
);
```
Danh mục sách có sẵn trong thư viện.

**Issued Status (Trạng thái Phát hành)**
```sql
CREATE TABLE issued_status
(
    issued_id VARCHAR(10) PRIMARY KEY,
    issued_member_id VARCHAR(30),
    issued_book_name VARCHAR(80),
    issued_date DATE,
    issued_book_isbn VARCHAR(50),
    issued_emp_id VARCHAR(10),
    FOREIGN KEY (issued_member_id) REFERENCES members(member_id),
    FOREIGN KEY (issued_emp_id) REFERENCES employees(emp_id),
    FOREIGN KEY (issued_book_isbn) REFERENCES books(isbn)
);
```
Ghi nhận các sách được phát hành cho thành viên.

**Return Status (Trạng thái Trả Sách)**
```sql
CREATE TABLE return_status
(
    return_id VARCHAR(10) PRIMARY KEY,
    issued_id VARCHAR(30),
    return_book_name VARCHAR(80),
    return_date DATE,
    return_book_isbn VARCHAR(50),
    FOREIGN KEY (return_book_isbn) REFERENCES books(isbn),
    FOREIGN KEY (issued_id) REFERENCES issued_status(issued_id)
);
```
Ghi nhận các sách được trả lại.

```


### 2. Thao tác CRUD (Create, Read, Update, Delete)

**Task 1: Tạo bản ghi Sách mới**

Chèn một cuốn sách mới vào bảng `books`:

```sql
INSERT INTO books(isbn, book_title, category, rental_price, status, author, publisher)
VALUES 
('978-1-60129-456-2', 'To Kill a Mockingbird', 'Classic', 6.00, 'yes', 'Harper Lee', 'J.B. Lippincott & Co.');
```

**Task 2: Cập nhật địa chỉ của Thành viên**

Cập nhật địa chỉ của thành viên có ID 'C101':

```sql
UPDATE members 
SET member_address = '125 Main St'
WHERE member_id = 'C101';
```

**Task 3: Xóa bản ghi khỏi Bảng Trạng thái Phát hành**

Xóa bản ghi với issued_id = 'IS106':

```sql
DELETE FROM issued_status 
WHERE issued_id = 'IS106';
```

**Task 4: Lấy tất cả các Sách được Phát hành bởi một Nhân viên cụ thể**

Lấy danh sách tất cả các sách được phát hành bởi nhân viên có emp_id = 'E101':

```sql
SELECT issued_book_name
FROM issued_status
WHERE issued_emp_id = 'E101';
```

**Task 5: Liệt kê các Thành viên đã Phát hành nhiều hơn một Sách**

Tìm các thành viên đã phát hành nhiều hơn một cuốn sách:

```sql
SELECT issued_member_id, COUNT(*) AS number
FROM issued_status
GROUP BY issued_member_id
HAVING COUNT(*) > 1
ORDER BY number DESC;
```



### 3. Phân tích Dữ liệu & Kết quả tìm kiếm

**Task 7: Lấy tất cả các Sách trong một Thể loại cụ thể**

Lấy tất cả các sách thuộc thể loại 'Classic':

```sql
SELECT * FROM books 	
WHERE category = 'Classic';
```

**Task 8: Tính Tổng doanh thu Cho thuê theo Thể loại**

Tính tổng doanh thu cho từng thể loại sách:

```sql
SELECT
    b.category,
    SUM(b.rental_price) AS total_price,
    COUNT(*) AS number_of_books
FROM books b
JOIN issued_status t ON b.isbn = t.issued_book_isbn
GROUP BY b.category;
```

**Task 9: Liệt kê Các Thành viên đã Đăng ký Gần đây nhất**

Lấy danh sách các thành viên được sắp xếp theo ngày đăng ký (mới nhất trước):

```sql
SELECT *
FROM members
ORDER BY reg_date DESC;
```

**Task 10: Liệt kê Nhân viên với Thông tin Chi nhánh của họ**

Lấy thông tin nhân viên cùng với chi nhánh của họ:

```sql
SELECT
    e.emp_name,
    b.branch_id,
    b.branch_address,
    b.contact_no
FROM employees e
JOIN branch b ON e.branch_id = b.branch_id
ORDER BY b.branch_id;
```

**Task 11: Tạo Bảng các Sách có Giá Cho thuê Cao**

Tạo bảng mới chứa các sách có giá cho thuê > 7.00:

```sql
CREATE TABLE expensive_books AS
SELECT * FROM books
WHERE rental_price > 7.00;
```

**Task 12: Lấy Danh sách các Sách chưa được Trả**

Lấy danh sách các sách đã phát hành nhưng chưa được trả:

```sql
SELECT
    ist.*
FROM issued_status AS ist
LEFT JOIN return_status AS rs
    ON rs.issued_id = ist.issued_id
WHERE rs.issued_id IS NULL;
```



### 4. Thao tác SQL Nâng cao

**Task 13: Xác định các Thành viên có Sách Quá hạn**

Tìm các thành viên có sách quá hạn (giả định kỳ hạn trả là 30 ngày). Truy vấn này sử dụng CTE để tính toán số ngày:

```sql
WITH date_renting AS (
SELECT
    m.*,
    t.issued_date,
    rs.return_date,
    rs.return_date - t.issued_date AS day_of_renting
FROM members m
JOIN issued_status t ON m.member_id = t.issued_member_id
LEFT JOIN return_status rs ON rs.issued_id = t.issued_id
)
SELECT *
FROM date_renting
WHERE day_of_renting > 30 OR return_date IS NULL;
```

**Task 14: Cập nhật Trạng thái Sách khi Trả (Procedure)**

Cập nhật trạng thái sách thành "available" (yes) khi được trả lại dựa trên bảng `return_status`.

**Task 15: Báo cáo Hiệu suất Chi nhánh**

Tạo báo cáo hiệu suất cho mỗi chi nhánh, hiển thị số sách được phát hành, số sách được trả, và tổng doanh thu:

```sql
SELECT
    b.branch_id,
    b.manager_id,
    COUNT(rs.issued_id) AS Rent,
    COUNT(rs.return_id) AS returned,
    SUM(bk.rental_price) AS Revenue
FROM branch b
JOIN employees e ON b.branch_id = e.branch_id
JOIN issued_status t ON t.issued_emp_id = e.emp_id
JOIN return_status rs ON rs.issued_id = t.issued_id
JOIN books bk ON t.issued_book_isbn = bk.isbn
GROUP BY b.branch_id, b.manager_id
ORDER BY Revenue DESC;
```



## Kết luận

Dự án này minh họa việc ứng dụng các kỹ năng SQL trong việc thiết kế và quản lý một hệ thống thư viện. Từ thiết lập cơ sở dữ liệu, tới các thao tác CRUD, và các truy vấn phức tạp, dự án này cung cấp nền tảng vững chắc cho việc quản lý và phân tích dữ liệu.

## Cách sử dụng

1. **Chuẩn bị Dữ liệu**: Các tệp CSV được cung cấp để nạp dữ liệu:
   - `branch.csv` - Dữ liệu chi nhánh
   - `employees.csv` - Dữ liệu nhân viên
   - `members.csv` - Dữ liệu thành viên
   - `books.csv` - Dữ liệu sách
   - `issued_status.csv` - Dữ liệu phát hành
   - `return_status.csv` - Dữ liệu trả sách

2. **Chạy SQL Script**: Thực thi file `app_library.sql` để:
   - Tạo các bảng
   - Nạp dữ liệu
   - Chạy các truy vấn và phân tích

3. **Khám phá và Tùy chỉnh**: Điều chỉnh các truy vấn theo nhu cầu cụ thể để phân tích các khía cạnh khác nhau của hệ thống.

## Công nghệ sử dụng

- **Database**: PostgreSQL (hoặc SQL Database tương thích)
- **Language**: SQL (Standard SQL with PostgreSQL extensions)
- **Data Format**: CSV

## Tài liệu bổ sung

- Xem file [app_library.sql](app_library.sql) để có toàn bộ script SQL
- Các tệp CSV chứa dữ liệu mẫu cho hệ thống

