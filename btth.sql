create database it202_ss10_btth;
use it202_ss10_btth;

-- thao tác 1: tạo bảng
create table Patients (
    Patient_id varchar(5) primary key,
    full_name varchar(50) not null,
    Admission_Time datetime default now()
);

create table Vitals_Log (
    Log_id int primary key auto_increment,
    Patient_id varchar(5),
    Heart_rate INT CHECK (Heart_rate > 0),
    blood_pressure varchar(50),
    record_time datetime default now(),
    foreign key (Patient_id) references Patients(Patient_id)
);

-- thao tác 2: tối ưu hóa câu lệnh truy vấn
create index composite_index ON Vitals_Log(Patient_id, record_time);

-- thao tác 3: xây dựng dashboard hiển thị
create or replace view ER_Dashboard_View as
select 
    p.Patient_id,
    p.full_name, 
    
    -- nhiệm vụ 1
    case 
        when v.Heart_rate is null then 'Pending'
        else v.Heart_rate
    end as Current_Heart_Rate,
    
    -- nhiệm vụ 2
    case 
        when v.Heart_rate > 120 or v.Heart_rate < 50 then 'CRITICAL'
        when v.Heart_rate is null then 'UNKNOWN'
        else 'STABLE'
    end as Urgency_Level
from Patients p
left join Vitals_Log v on p.Patient_id = v.Patient_id;

-- Thao tác 4: Kiểm tra tính bảo mật
update ER_Dashboard_View 
set Current_Heart_Rate = 90 
where Patient_id = 'P001';

/* Nhận xét : Hệ thống đã ngăn chặn hành vi thay đổi dữ liệu trực tiếp trên màn hình Dashboard thông qua View khi chạy lệnh
update trên ER_Dashboard_View, MySQL sẽ từ chối và báo lỗi.