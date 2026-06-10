-- Library System Management SQL Project

-- CREATE DATABASE library;

-- Create table "Branch"
DROP TABLE IF EXISTS branch;
CREATE TABLE branch
(
            branch_id VARCHAR(10) PRIMARY KEY,
            manager_id VARCHAR(10),
            branch_address VARCHAR(30),
            contact_no VARCHAR(15)
);


-- Create table "Employee"
DROP TABLE IF EXISTS employees;
CREATE TABLE employees
(
            emp_id VARCHAR(10) PRIMARY KEY,
            emp_name VARCHAR(30),
            position VARCHAR(30),
            salary DECIMAL(10,2),
            branch_id VARCHAR(10),
            FOREIGN KEY (branch_id) REFERENCES  branch(branch_id)
);


-- Create table "Members"
DROP TABLE IF EXISTS members;
CREATE TABLE members
(
            member_id VARCHAR(10) PRIMARY KEY,
            member_name VARCHAR(30),
            member_address VARCHAR(30),
            reg_date DATE
);



-- Create table "Books"
DROP TABLE IF EXISTS books;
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



-- Create table "IssueStatus"
DROP TABLE IF EXISTS issued_status;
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



-- Create table "ReturnStatus"
DROP TABLE IF EXISTS return_status;
CREATE TABLE return_status
(
            return_id VARCHAR(10) PRIMARY KEY,
            issued_id VARCHAR(30),
            return_book_name VARCHAR(80),
            return_date DATE,
            return_book_isbn VARCHAR(50),
            FOREIGN KEY (return_book_isbn) REFERENCES books(isbn)
);


ALTER TABLE return_status
DROP CONSTRAINT return_status_return_book_isbn_fkey;

ALTER TABLE return_status
ADD CONSTRAINT fk_return_issued
FOREIGN KEY (issued_id)
REFERENCES issued_status(issued_id);


-- Project TASK


-- ### 2. CRUD Operations


-- Task 1. Create a New Book Record
-- "978-1-60129-456-2', 'To Kill a Mockingbird', 'Classic', 6.00, 'yes', 'Harper Lee', 'J.B. Lippincott & Co.')"

INSERT INTO books(isbn, book_title, category, rental_price, status, author, publisher )
VALUES 
('978-1-60129-456-2', 'To Kill a Mockingbird', 'Classic', 6.00, 'yes', 'Harper Lee', 'J.B. Lippincott & Co.');

-- Task 2: Update an Existing Member's Address
UPDATE	members 
SET member_address = '125 Main St'
WHERE member_id = 'C101';


-- Task 3: Delete a Record from the Issued Status Table
-- Objective: Delete the record with issued_id = 'IS104' from the issued_status table.

DELETE FROM issued_status 
WHERE issued_id = 'IS106'

-- Task 4: Retrieve All Books Issued by a Specific Employee
-- Objective: Select all books issued by the employee with emp_id = 'E101'.

SELECT issued_book_name
FROM public.issued_status
WHERE issued_emp_id = 'E101'



-- Task 5: List Members Who Have Issued More Than One Book
-- Objective: Use GROUP BY to find members who have issued more than one book.
SELECT issued_member_id , count(*) AS number
FROM public.issued_status
GROUP BY issued_member_id
HAVING count(*) > 1
ORDER BY number DESC



-- ### 3. Data Analysis & Findings

-- Task 7. **Retrieve All Books in a Specific Category:
SELECT * FROM books 	
WHERE category = 'Classic'

-- Task 8: Find Total Rental Income by Category:
SELECT
	b.category,
	sum(b.rental_price)
	, count(*)
FROM
	books b
JOIN issued_status t ON
	b.isbn = t.issued_book_isbn
GROUP BY b.category 


-- Task 9. **List of the most recently registered members :
SELECT
	*
FROM
	members
ORDER BY
	reg_date DESC



-- Task 10: List Employees with Their Branch Manager's Name and their branch details**:
SELECT
	e.branch_id,
	b.branch_address,
	count(*)
FROM
	employees e
JOIN branch b ON
	e.branch_id = b.branch_id
GROUP BY
	e.branch_id, b.branch_address
	

SELECT
	e.emp_name , b.branch_id 
FROM
	employees e
JOIN branch b ON
	e.branch_id = b.branch_id
ORDER BY b.branch_id 



-- Task 11. Create a Table of Books with Rental Price Above a Certain Threshold
CREATE TABLE expensive_books AS
SELECT * FROM books
WHERE rental_price > 7.00;


-- Task 12: Retrieve the List of Books Not Yet Returned
SELECT
	ist.*
FROM
	issued_status AS ist
LEFT JOIN
return_status AS rs
ON
	rs.issued_id = ist.issued_id
WHERE
	rs.issued_id IS NULL;

    
/*
### Advanced SQL Operations

Task 13: Identify Members with Overdue Books
Write a query to identify members who have overdue books (assume a 30-day return period). Display the member's name, book title, issue date, and days overdue.
*/ 
WITH date_renting AS (
SELECT
	m.*,
	t.issued_date ,
	rs.return_date ,
	rs.return_date - t.issued_date AS day_of_renting
FROM
	members m
JOIN issued_status t 
ON
	m.member_id = t.issued_member_id
LEFT JOIN return_status rs 
ON
	rs.issued_id = t.issued_id )
SELECT
	*
FROM
	date_renting
WHERE
	day_of_renting > 30
	OR return_date IS NULL


/*Task 14: Update Book Status on Return (Procedure)
Write a query to update the status of books in the books table to "available" when they are returned (based on entries in the return_status table).


Task 15: Branch Performance Report
Create a query that generates a performance report for each branch, showing the number of books issued, the number of books returned, and the total revenue generated from book rentals.
*/ 
	
SELECT
	b.branch_id ,
	b.manager_id ,
	count(rs.issued_id) AS Rent ,
	count(rs.return_id) AS returned,
	sum(bk.rental_price) AS Revenue
FROM
	branch b
JOIN employees e 
ON
	b.branch_id = e.branch_id
JOIN issued_status t 
ON
	t.issued_emp_id = e.emp_id
JOIN return_status rs 
ON
	rs.issued_id = t.issued_id
JOIN books bk
ON
	t.issued_book_isbn  = bk.isbn
GROUP BY
	b.branch_id ,
	b.manager_id
ORDER BY
	Revenue DESC

	

	
