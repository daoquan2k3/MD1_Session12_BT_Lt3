create table ss12_lt2.products
(
    product_id serial primary key,
    name       varchar(50),
    stock      int
);

create table ss12_lt2.sales
(
    sale_id    serial primary key,
    product_id int references ss12_lt2.products (product_id),
    quantity   int
);

insert into ss12_lt2.products (product_id, name, stock)
values (1, 'Laptop', 2);

create or replace function ss12_lt2.before_insert_sales()
    returns trigger
as
$$
declare
    p_stock int;
begin
    select stock into p_stock from ss12_lt2.products where product_id = new.product_id;
    if new.quantity > p_stock then
        raise exception 'Không đủ số lượng';
    else
        return new;
    end if;
end;
$$ language plpgsql;

create or replace trigger trg_before_insert_sales before insert on ss12_lt2.sales
    for each row execute function ss12_lt2.before_insert_sales();

insert into ss12_lt2.sales (product_id, quantity)
values (1, 1);

--ss12_lt3
create or replace function ss12_lt2.after_insert_sales()
    returns trigger
as
$$
declare
    p_stock int;
begin
    select stock into p_stock from ss12_lt2.products where product_id = new.product_id;
    if new.quantity > p_stock then
        raise exception 'Không đủ số lượng';
    else
        update ss12_lt2.products
        set stock = stock - new.quantity
        where product_id = new.product_id;
    end if;
    return new;
end;
$$ language plpgsql;

create or replace trigger trg_before_insert_sales after insert on ss12_lt2.sales
    for each row execute function ss12_lt2.after_insert_sales();

insert into ss12_lt2.sales (product_id, quantity)
values (1, 1);
