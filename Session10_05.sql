create table customers (
	id serial primary key,
	name varchar(50) not null,
	email varchar(100) not null,
	phone varchar(15) not null,
	address varchar(100)
);

create table customers_log (
    log_id serial primary key,
    customer_id int,
    operation varchar(10) not null,
    old_data jsonb,                   
    new_data jsonb,                   
    changed_by varchar(100),           
    change_time timestamp default current_timestamp
);

create type operation as enum ('INSERT', 'UPDATE', 'DELETE');

-- Tạo hàm
create or replace function f_log_customers()
returns trigger as $$
begin
    if tg_op = 'INSERT' then
	insert into customers_log(
	customer_id, operation, old_data, new_data, changed_by
    )values (new.id, 'INSERT', null, to_jsonb(new),current_user);
	return new;
    elseif tg_op = 'UPDATE' then
	insert into customers_log(
	customer_id, operation, old_data, new_data, changed_by
    )values (new.id, 'UPDATE', to_jsonb(old), to_jsonb(new), current_user);
	return new;
    elseif tg_op = 'DELETE' then
	insert into customers_log(
	customer_id, operation, old_data, new_data, changed_by
    )values (old.id, 'DELETE', to_jsonb(old), null, current_user);
    return old;
    end if;
    return null;
end;
$$ language plpgsql;

--Tạo trigger
create trigger trg_log_customers
after insert or update or delete
on customers
for each row
execute function f_log_customers();

--Thực hành
-- Thêm khách hàng
insert into customers(name, email, phone, address)
values ('Nguyen Van An', 'an@gmail.com', '0901234567', 'Ha Noi');

-- Cập nhật khách hàng
update customers set phone = '0912345678'
where id = 1;

-- Xóa khách hàng
delete from customers
where id = 1;

--Xem bảng log
select * from customers_log order by change_time;
