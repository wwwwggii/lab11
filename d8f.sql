set mapreduce.framework.name=local;
set hive.exec.mode.local.auto=true;
use gmall;

drop table if exists dws_uv_log;
create table dws_uv_log stored as parquet location '/warehouse/gmall/dws/dws_uv_log/' as
select channel, count(distinct mid_id) as uv, count(*) as pv, count(distinct user_id) as login_uv
from dwd_page_log group by channel;

drop table if exists dws_sku_action_daycount;
create table dws_sku_action_daycount stored as parquet location '/warehouse/gmall/dws/dws_sku_action_daycount/' as
select sku_id, count(*) order_count, sum(sku_num) order_num, sum(order_price*sku_num) order_amount
from dwd_order_detail group by sku_id;

drop table if exists dws_order_province_daycount;
create table dws_order_province_daycount stored as parquet location '/warehouse/gmall/dws/dws_order_province_daycount/' as
select province_id, count(*) order_count, sum(final_total_amount) order_amount, count(distinct user_id) order_user_count
from dwd_order_info group by province_id;

drop table if exists dws_user_order_daycount;
create table dws_user_order_daycount stored as parquet location '/warehouse/gmall/dws/dws_user_order_daycount/' as
select user_id, count(*) order_count, sum(final_total_amount) order_amount, max(create_time) last_order_time
from dwd_order_info group by user_id;

drop table if exists dws_payment_daycount;
create table dws_payment_daycount stored as parquet location '/warehouse/gmall/dws/dws_payment_daycount/' as
select user_id, payment_type, count(*) payment_count, sum(total_amount) payment_amount
from dwd_payment_info group by user_id, payment_type;

show tables like 'dws_*';
select * from dws_uv_log;
select * from dws_sku_action_daycount limit 5;
select * from dws_order_province_daycount limit 5;
select * from dws_user_order_daycount limit 5;
select * from dws_payment_daycount limit 5;
