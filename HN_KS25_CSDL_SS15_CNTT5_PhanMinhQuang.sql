create database ss15;
use ss15;


-- tạo bảng sinh viên
create table students (
    student_id varchar(5) primary key,
    full_name varchar(50) not null,
    total_debt decimal(10,2) default 0
);


-- tạo bảng môn học
create table subjects (
    subject_id varchar(5) primary key,
    subject_name varchar(50) not null,
    credits int check (credits > 0)
);

-- tạo bảng điểm
create table grades (
    student_id varchar(5),
    subject_id varchar(5),
    score decimal(4,2) check (score between 0 and 10),
    primary key(student_id, subject_id),
    foreign key(student_id)references students(student_id),
    foreign key(subject_id)references subjects(subject_id)
);

-- tạo bảng log sửa điểm
create table grade_log (
    log_id int primary key auto_increment,
    student_id varchar(5),
    old_score decimal(4,2),
    new_score decimal(4,2),
    change_date datetime default current_timestamp,
	foreign key(student_id)references students(student_id)
);

-- thêm dữ liệu
insert into students (student_id, full_name, total_debt) values
('SV01', 'Nguyen Van An', 6000000),
('SV03', 'Tran Minh Duc', 3000000),
('SV04', 'Le Thu Ha', 0);

insert into subjects (subject_id, subject_name, credits) values
('MH01', 'Co so du lieu', 3),
('MH02', 'Lap trinh Java', 4),
('MH03', 'Thiet ke Web', 3);

insert into grades (student_id, subject_id, score) values
('SV01', 'MH01', 8.5),
('SV01', 'MH02', 3.5),
('SV03', 'MH01', 7.0),
('SV04', 'MH03', 2.5);


-- câu 1
-- trigger kiểm tra điểm hợp lệ
delimiter $$
create trigger tg_check_score
before insert on grades
for each row
begin

    if new.score < 0 then
        set new.score = 0;
    end if;

    if new.score > 10 then
        set new.score = 10;
    end if;

end $$
delimiter ;

insert into grades(student_id, subject_id, score)
values('SV03', 'MH02', 15);
select * from grades;

-- câu 2
-- transaction thêm sinh viên mới

start transaction;
insert into students(
    student_id,
    full_name
)

values(
    'SV02',
    'Ha Bich Ngoc'
);

update students
set total_debt = 5000000
where student_id = 'SV02';
commit;

select * from students;

-- câu 3
-- trigger ghi log khi sửa điểm
delimiter $$
create trigger tg_log_grade_update
after update on grades
for each row
begin

    insert into grade_log(
        student_id,
        old_score,
        new_score,
        change_date
    )

    values(
        old.student_id,
        old.score,
        new.score,
        now()
    );

end $$
delimiter ;

update grades
set score = 1
where student_id = 'SV04'
and subject_id = 'MH03';
select * from grade_log;


-- câu 4
-- procedure đóng học phí
delimiter $$
create procedure sp_pay_tuition()
begin

    declare current_debt decimal(10,2);

    start transaction;

    update students
    set total_debt = total_debt - 2000000
    where student_id = 'SV01';

    select total_debt
    into current_debt
    from students
    where student_id = 'SV01';

    if current_debt < 0 then

        rollback;

    else

        commit;

    end if;

end $$
delimiter ;
call sp_pay_tuition();
select * from students;


drop database ss15;