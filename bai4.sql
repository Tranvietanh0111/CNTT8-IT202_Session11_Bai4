
/*
in p_patient_id int
in p_phone varchar(15)
out p_total_due decimal(18,2)
out p_message varchar(100)

cách 1:
kiểm tra nếu p_patient_id khác null thì chạy câu lệnh select...where patient_id = p_patient_id 
nếu p_phone khác null thì chạy câu lệnh select...where phone = p_phone
cách 2:
chạy duy nhất một câu lệnh lấy dữ liệu với điều kiện: 
where (p_patient_id is null or p.patient_id = p_patient_id) and (p_phone is null or p.phone = p_phone)


bước 1: kiểm tra nếu cả p_patient_id và p_phone đều null thì gán nợ = 0, báo lỗi và kết thúc ngay (
bước 2: thiết lập mặc định p_total_due = -1 để làm dấu kiểm tra xem có tìm thấy dữ liệu hay không
bước 3: rẽ nhánh if nếu có p_patient_id -> truy vấn nợ theo id bảng patient_invoices nối với bảng patients
bước 4: rẽ nhánh elseif nếu chỉ có p_phone -> truy vấn nợ theo số điện thoại.
bước 5: kiểm tra biến p_total_due. nếu vẫn bằng -1, gán lại bằng 0 và báo lỗi "không tìm thấy" ngược lại thì báo "thành công".
*/

delimiter //

drop procedure if exists getpatientdebt //

create procedure getpatientdebt(
    in p_patient_id int,
    in p_phone varchar(15),
    out p_total_due decimal(18,2),
    out p_message varchar(100)
)
begin
    if p_patient_id is null and p_phone is null then
        set p_total_due = 0;
        set p_message = 'loi: phai nhap it nhat id hoac so dien thoai de tra cuu!';
    else
        set p_total_due = -1;
        if p_patient_id is not null then
            select co_no.total_due into p_total_due
            from patient_invoices co_no
            join patients bn on co_no.patient_id = bn.patient_id
            where bn.patient_id = p_patient_id;
			elseif p_phone is not null then
            select co_no.total_due into p_total_due
            from patient_invoices co_no
            join patients bn on co_no.patient_id = bn.patient_id
            where bn.phone = p_phone;
        end if;
        if p_total_due = -1 then
            set p_total_due = 0;
            set p_message = 'khong tim thay thong tin benh nhan tren he thong.';
        else
            set p_message = 'tra cuu cong no thanh cong.';
        end if;
    end if;
end //
delimiter ;

-- kiem thu
call getpatientdebt(1, null, @debt, @msg);
select @debt as tong_no, @msg as trang_thai;
call getpatientdebt(null, '0912222333', @debt, @msg);
select @debt as tong_no, @msg as trang_thai;
call getpatientdebt(null, null, @debt, @msg);
select @debt as tong_no, @msg as trang_thai;
call getpatientdebt(9999, null, @debt, @msg);
select @debt as tong_no, @msg as trang_thai;