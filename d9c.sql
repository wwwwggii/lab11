set mapreduce.framework.name=local;
set hive.exec.mode.local.auto=true;
use gmall;

drop table if exists dwt_user_topic;
create table dwt_user_topic stored as parquet location '/warehouse/gmall/dwt/dwt_user_topic/' as
select u.id as user_id, u.name as user_name, u.user_level, u.create_time as register_time,
       nvl(d.order_count,0) as order_count, nvl(d.order_amount,0) as order_amount,
       nvl(p.payment_count,0) as payment_count, nvl(p.payment_amount,0) as payment_amount,
       nvl(c.cart_count,0) as cart_count, nvl(m.comment_count,0) as comment_count
from dwd_user_info u
left join (select user_id, count(*) order_count, sum(final_total_amount) order_amount from dwd_order_info group by user_id) d on u.id=d.user_id
left join (select user_id, count(*) payment_count, sum(payment_amount) payment_amount from dwd_payment_info group by user_id) p on u.id=p.user_id
left join (select user_id, count(*) cart_count from dwd_cart_info group by user_id) c on u.id=c.user_id
left join (select user_id, count(*) comment_count from dwd_comment_info group by user_id) m on u.id=m.user_id;

drop table if exists dwt_sku_topic;
create table dwt_sku_topic stored as parquet location '/warehouse/gmall/dwt/dwt_sku_topic/' as
select s.id as sku_id, s.sku_name, s.category3_id,
       nvl(o.order_count,0) as order_count, nvl(o.order_num,0) as order_num, nvl(o.order_amount,0) as order_amount
from dwd_sku_info s
left join (select sku_id, count(*) order_count, sum(sku_num) order_num, sum(order_price*sku_num) order_amount from dwd_order_detail group by sku_id) o
on s.id=o.sku_id;

drop table if exists dwt_area_topic;
create table dwt_area_topic stored as parquet location '/warehouse/gmall/dwt/dwt_area_topic/' as
select p.id as province_id, p.name as province_name, p.region_id,
       nvl(o.order_count,0) as order_count, nvl(o.order_amount,0) as order_amount, nvl(o.order_user_count,0) as order_user_count
from dwd_base_province p
left join (select province_id, count(*) order_count, sum(final_total_amount) order_amount, count(distinct user_id) order_user_count from dwd_order_info group by province_id) o
on p.id=o.province_id;

show tables like 'dwt_*';
select user_id,login_name,order_count,order_amount,payment_count,payment_amount,cart_count,comment_count from dwt_user_topic where order_count>0 limit 5;
select sku_id,sku_name,order_count,order_num,order_amount from dwt_sku_topic where order_count>0 limit 5;
select * from dwt_area_topic where order_count>0 limit 5;
