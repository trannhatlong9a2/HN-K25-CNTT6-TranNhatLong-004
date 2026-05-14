create database hackathon_final;
use hackathon_final;
-- Tạo bảng Reader
create table Readers (
	reader_id int primary key auto_increment,
    full_name varchar(255) not null,
    email varchar(255) not null unique,
    phone_number varchar(20) not null unique,
    created_at date default (current_date)
);
-- Tạo bảng Membership_Details
create table Membership_Details (
	card_id varchar(20) primary key,
    reader_id int not null,
    foreign key (reader_id) references Readers(reader_id),
    card_rank varchar(20) check (card_rank in ('Standard', 'VIP')),
    expiry_date date not null,
    citizen_id varchar(20) not null unique
);
-- Tạo bảng Categories
create table Categories  (
	category_id int primary key auto_increment,
    category_name varchar(255) not null unique,
    description varchar(255) not null
);
-- Tạo vảng Books
create table Books (
	book_id int primary key auto_increment,
    title varchar(255) not null unique,
    author varchar(255) not null,
    category_id int not null,
    foreign key (category_id) references Categories(category_id),
    price decimal(10,2) not null check (price > 0),
    stock_quantity decimal(10,2) not null check (stock_quantity >=0)
);
-- Tạo bảng Loan_Records
create table Loan_Records (
	loan_id int primary key,
    reader_id int not null,
    foreign key (reader_id) references Readers(reader_id),
    book_id int not null,
    foreign key (book_id) references Books(book_id),
    borrow_date date not null,
    due_date date not null,
    check(day(due_date) > day(borrow_date)),
    return_date date 
);
-- Chèn dữ liệu 
insert into Readers(full_name,email,phone_number,created_at) value 
('Nguyen Van A','anv@gmail.com',901234567,'2022/1/15'),
('Tran Thi B','btt@gmail.com',912345678,'2022/5/20'),
('Le Van C','cle@yahoo.com',922334455,'2023/2/10'),
('Pham Minh D','dpham@hotmail.com',933445566,'2023/11/5'),
('Hoang Anh E','ehoang@gmail.com',944556677,'2023/1/12');
insert into Membership_Details(card_id,reader_id,card_rank,expiry_date,citizen_id) value 
('CARD-001',1,'Standard','2025/1/15',123456789),
('CARD-002',2,'VIP','2025/5/20',234567890),
('CARD-003',3,'Standard','2024/2/10',345678901),
('CARD-004',4,'VIP','2025/11/5',456789012),
('CARD-005',5,'Standard','2026/1/12',567890123);
insert into Categories(category_name,description) value 
('IT','Sách về công nghệ thông tin và lập trình'),
('Kinh Te','Sách kinh doanh, tài chính, khởi nghiệp'),
('Van Hoc','Tiểu thuyết, truyện ngắn, thơ'),
('Ngoai Ngu','Sách học tiếng Anh, Nhật, Hàn'),
('Lich Su','Sách nghiên cứu lịch sử, văn hóa');
insert into Books(title,author,category_id,price,stock_quantity) value 
('Clean Code','Robert C. Martin',1,450000,10),
('Dac Nhan Tam','Dale Carnegie',2,150000,50),
('Harry Potter 1','J.K. Rowling',3,250000,5),
('IELTS Reading','Cambridge',4,180000,0),
('Dai Viet Su Ky','Le Van Huu',5,300000,20);
insert into Loan_Records(loan_id,reader_id,book_id,borrow_date,due_date,return_date) value
(101,1,1,'2023/11/15','2023/11/22','2023/11/20'),
(102,2,2,'2023/12/1','2023/12/8','2023/12/5'),
(103,1,3,'2024/1/10','2024/1/17',null),
(104,3,4,'2023/5/20','2023/5/27',null),
(105,4,1,'2023/1/18','2024/1/25',null);
set sql_safe_updates = 0;
update Loan_Records
set due_date = day(due_date) + 7
where reader_id = 3 and return_date is null;
delete from Loan_Records
where return_date is not null and borrow_date < '2023-10-1';
-- Phần 2:Truy vấn dữ liễu cơ bản 
-- Câu 1 (5đ): Viết câu lệnh lấy ra danh sách các cuốn sách (book_id, title, price) thuộc danh mục 'IT' và có giá bán lớn hơn 200.000 VNĐ.
select book_id, title, price
from Books
where category_id = 1 and price > 200000;
-- Câu 2 (5đ): Lấy ra thông tin độc giả (reader_id, full_name, email) đã đăng ký tài khoản trong năm 2022 và có địa chỉ Email thuộc tên miền '@gmail.com'.
select reader_id, full_name, email
from readers 
where year(created_at) = 2022 and email like '%@gmail.com';
-- Hiển thị danh sách 5 cuốn sách có giá trị cao nhất, sắp xếp theo thứ tự giảm dần. Yêu cầu sử dụng LIMIT và OFFSET để bỏ qua 2 cuốn sách đắt nhất đầu tiên (lấy từ cuốn thứ 3 đến thứ 7)
select title,author,category_id,price,stock_quantity
from Books 
order by price desc
limit 5 offset 2;
-- Phần 3 : TRUY VẤN DỮ LIỆU NÂNG CAO (20 ĐIỂM)
-- Câu 1 (6đ): Viết truy vấn để hiển thị các thông tin gồm: Mã phiếu, Tên độc giả, Tên sách, Ngày mượn, Ngày trả. Chỉ hiển thị các đơn mượn chưa trả sách
select loan_id,full_name,title,borrow_date,return_date
from readers r
left join loan_records lr on r.reader_id = lr.reader_id
left join books b on b.book_id = lr.book_id;
-- Câu 2 (7đ): Tính tổng số lượng sách đang tồn kho (stock_quantity) của từng danh mục (category_name). Chỉ hiển thị những danh mục có tổng tồn kho lớn hơn 10.
select cr.category_id,cr.category_name,sum(b.stock_quantity) as total_quantity
from categories cr 
inner join books b on b.category_id = cr.category_id
group by cr.category_id,cr.category_name
having sum(b.stock_quantity) > 10;
-- Câu 3 (7đ): Tìm ra thông tin độc giả (full_name) có hạng thẻ là 'VIP' nhưng chưa từng mượn cuốn sách nào có giá trị lớn hơn 300.000 VNĐ.
select r.full_name,r.email,r.phone_number,b.price,md.card_rank,count(b.book_id) as count_borrow
from books b 
inner join loan_records lr on b.book_id = lr.book_id 
inner join membership_details md on md.reader_id = lr.reader_id 
inner join readers r on md.reader_id = r.reader_id
where md.card_rank = 'VIP'
group by r.full_name 
having count(b.book_id) <= 0 and  b.price > 300000;

-- Phần 4:INDEX VÀ VIEW (10 ĐIỂM)
-- Câu 1 (5đ): Tạo một Composite Index đặt tên là idx_loan_dates trên bảng Loan_Records bao gồm hai cột: borrow_date và return_date để tăng tốc độ truy vấn lịch sử mượn.
create index idx_loan_dates on Loan_Records(borrow_date ,return_date );
-- Câu 2 (5đ): Tạo một View tên là vw_overdue_loans hiển thị: Mã phiếu, Tên độc giả, Tên sách, Ngày mượn, Ngày dự kiến trả. View này chỉ chứa các bản ghi mà ngày hiện tại (CURDATE) đã vượt quá ngày dự kiến trả và sách chưa được trả.
create view vw_overdue_loans as 
select loan_id,full_name,title,borrow_date,return_date
from readers r
inner join loan_records lr on r.reader_id = lr.reader_id
inner join books b on b.book_id = lr.book_id
where curdate() > due_date and return_date is null;
select * from vw_overdue_loans;


