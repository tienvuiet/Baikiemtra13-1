create database studentdb;
use studentdb;

-- 1. bảng khoa
create table department (
    deptid char(5) primary key,
    deptname varchar(50) not null
);

-- 2. bảng sinh viên
create table student (
    studentid char(6) primary key,
    fullname varchar(50),
    gender varchar(10),
    birthdate date,
    deptid char(5),
    foreign key (deptid) references department(deptid)
);

-- 3. bảng môn học
create table course (
    courseid char(6) primary key,
    coursename varchar(50),
    credits int
);

-- 4. bảng đăng ký
create table enrollment (
    studentid char(6),
    courseid char(6),
    score float,
    primary key (studentid, courseid),
    foreign key (studentid) references student(studentid),
    foreign key (courseid) references course(courseid)
);

-- dữ liệu
insert into department values
('it','information technology'),
('ba','business administration'),
('acc','accounting');

insert into student values
('s00001','nguyen an','male','2003-05-10','it'),
('s00002','tran binh','male','2003-06-15','it'),
('s00003','le hoa','female','2003-08-20','ba'),
('s00004','pham minh','male','2002-12-12','acc'),
('s00005','vo lan','female','2003-03-01','it'),
('s00006','do hung','male','2002-11-11','ba'),
('s00007','nguyen mai','female','2003-07-07','acc'),
('s00008','tran phuc','male','2003-09-09','it');

insert into course values
('c00001','database systems',3),
('c00002','c programming',3),
('c00003','microeconomics',2),
('c00004','financial accounting',3);

insert into enrollment values
('s00001','c00001',8.5),
('s00001','c00002',7.0),
('s00002','c00001',6.5),
('s00003','c00003',7.5),
('s00004','c00004',8.0),
('s00005','c00001',9.0),
('s00006','c00003',6.0),
('s00007','c00004',7.0),
('s00008','c00001',5.5),
('s00008','c00002',6.5);

-- phần a – cơ bản
-- câu 1: Tạo View View_StudentBasic hiển thị: StudentID, FullName , DeptName. Sau đó truy vấn toàn bộ View_StudentBasic;
create or replace view view_studentbasic as
select s.studentid, s.fullname, d.deptname
from student s
join department d on d.deptid = s.deptid;
select * from view_studentbasic;
-- câu 2: Tạo Regular Index cho cột FullName của bảng Student.
create index idx_student_fullname on student(fullname);
-- câu 3:Viết Stored Procedure GetStudentsIT
-- ●	Không có tham số
-- ●	Chức năng: hiển thị toàn bộ sinh viên thuộc khoa Information Technology trong bảng Student + DeptName từ bảng Department.
-- ●	Gọi đến procedue GetStudentsIT.

delimiter $$
create procedure getstudentsit()
begin
    select s.studentid, s.fullname, s.gender, s.birthdate, d.deptname
    from student s
    join department d on d.deptid = s.deptid
    where d.deptname = 'information technology';
end $$
delimiter ;
call getstudentsit();
-- phần b – khá
-- câu 4a: view đếm sinh viên theo khoa
create or replace view view_studentcountbydept as
select d.deptname, count(s.studentid) as totalstudents
from department d
left join student s on s.deptid = d.deptid
group by d.deptid, d.deptname;
-- câu 4b: khoa có nhiều sinh viên nhất
select deptname, totalstudents
from view_studentcountbydept
where totalstudents = (
    select max(totalstudents) from view_studentcountbydept
);

-- câu 5: procedure sinh viên điểm cao nhất theo môn
delimiter $$
create procedure gettopscorestudent(in p_courseid char(6))
begin
    select 
        c.courseid, c.coursename,
        s.studentid, s.fullname,
        e.score
    from enrollment e
    join student s on s.studentid = e.studentid
    join course c on c.courseid = e.courseid
    where e.courseid = p_courseid
      and e.score = (
          select max(score)
          from enrollment
          where courseid = p_courseid
      );
end $$
delimiter ;
call gettopscorestudent('c00001');

-- bai 6 
-- a) – Tạo VIEW
create or replace view view_it_enrollment_db as
select
    e.studentid,
    e.courseid,
    e.score
from enrollment e
join student s on s.studentid = e.studentid
join department d on d.deptid = s.deptid
where d.deptid = 'it'
  and e.courseid = 'c00001'
with check option;

-- b)Viết Stored Procedure UpdateScore_IT_DB
delimiter $$
create procedure updatescore_it_db(
    in p_studentid char(6),
    inout p_newscore float
)
begin
    if p_newscore > 10 then
        set p_newscore = 10;
    end if;
    update view_it_enrollment_db
    set score = p_newscore
    where studentid = p_studentid
      and courseid = 'c00001';
end $$
delimiter ;

-- c) GỌI THỦ TỤC
-- viết lệnh CALL để kiểm tra thủ tục:
set @newscore = 11.5;
call updatescore_it_db('s00001', @newscore);
select @newscore as diem_sau_khi_ep;
select * from view_it_enrollment_db;


