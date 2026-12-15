set mapreduce.framework.name=local;
set hive.exec.mode.local.auto=true;
use gmall;

drop table if exists dws_uv_log;
create table dws_uv_log stored as parquet location '/warehouse/gmall/dws/dws_uv_log/' as
select channel, count(distinct mid_id) as uv, count(*) as pv, count(distinct user_id) as login_uv
from dwd_page_log group by channel;

drop table if exists dws_user_action_daycount;
create table dws_user_action_daycount stored as parquet location '/warehouse/gmall/dws/dws_user_action_daycount/' as
select u.id as user_id, u.name as user_name,
       nvl(o.order_count,0) order_count, nvl(o.order_amount,0) order_amount,
       nvl(p.payment_count,0) payment_count, nvl(p.payment_amount,0) payment_amount,
       nvl(c.cart_count,0) cart_count, nvl(c.cart_num,0) cart_num,
       nvl(m.comment_count,0) comment_count
from dwd_user_info u
left join (select user_id, count(*) order_count, sum(final_total_amount) order_amount from dwd_order_info group by user_id) o on u.id=o.user_id
left join (select user_id, count(*) payment_count, sum(payment_amount) payment_amount from dwd_payment_info group by user_id) p on u.id=p.user_id
left join (select user_id, count(*) cart_count, sum(sku_num) cart_num from dwd_cart_info group by user_id) c on u.id=c.user_id
left join (select user_id, count(*) comment_count from dwd_comment_info group by user_id) m on u.id=m.user_id;

drop table if exists dws_sku_action_daycount;
create table dws_sku_action_daycount stored as parquet location '/warehouse/gmall/dws/dws_sku_action_daycount/' as
select sku_id, count(*) order_count, sum(sku_num) order_num, sum(order_price*sku_num) order_amount
from dwd_order_detail group by sku_id;

drop table if exists dws_order_province_daycount;
create table dws_order_province_daycount stored as parquet location '/warehouse/gmall/dws/dws_order_province_daycount/' as
select province_id, count(*) order_count, sum(final_total_amount) order_amount, count(distinct user_id) order_user_count
from dwd_order_info group by province_id;

show tables like 'dws_*';
select * from dws_uv_log;
select * from dws_sku_action_daycount limit 5;
select user_id,login_name,order_count,order_amount,payment_count,cart_count,comment_count from dws_user_action_daycount where order_count>0 limit 5;
select * from dws_order_province_daycount limit 5;
