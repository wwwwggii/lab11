set mapreduce.framework.name=local;
set hive.exec.mode.local.auto=true;
use gmall;

drop table if exists ads_gmv_daycount;
create table ads_gmv_daycount stored as parquet location '/warehouse/gmall/ads/ads_gmv_daycount/' as
select '2021-01-26' as dt,
       (select count(*) from dwd_order_info) as order_count,
       (select nvl(sum(final_total_amount),0) from dwd_order_info) as order_amount,
       (select nvl(sum(payment_amount),0) from dwd_payment_info) as payment_amount,
       (select count(distinct user_id) from dwd_order_info) as order_user_count,
       (select nvl(sum(sku_num),0) from dwd_order_detail) as order_sku_num;

drop table if exists ads_uv_daycount;
create table ads_uv_daycount stored as parquet location '/warehouse/gmall/ads/ads_uv_daycount/' as
select '2021-01-26' as dt, count(distinct mid_id) as uv, count(*) as pv, count(distinct user_id) as login_uv
from dwd_page_log;

drop table if exists ads_order_by_province;
create table ads_order_by_province stored as parquet location '/warehouse/gmall/ads/ads_order_by_province/' as
select province_id, province_name, order_count, order_amount, order_user_count
from dwt_area_topic where order_count>0 order by order_amount desc;

drop table if exists ads_sku_top10;
create table ads_sku_top10 stored as parquet location '/warehouse/gmall/ads/ads_sku_top10/' as
select sku_id, sku_name, order_count, order_num, order_amount
from dwt_sku_topic where order_count>0 order by order_amount desc limit 10;

drop table if exists ads_category1_sale;
create table ads_category1_sale stored as parquet location '/warehouse/gmall/ads/ads_category1_sale/' as
select c1.name as category1_name, sum(od.order_price*od.sku_num) as sale_amount, sum(od.sku_num) as sale_num
from dwd_order_detail od
join dwd_sku_info sk on od.sku_id=sk.id
join dwd_base_category3 c3 on sk.category3_id=c3.id
join dwd_base_category2 c2 on c3.category2_id=c2.id
join dwd_base_category1 c1 on c2.category1_id=c1.id
group by c1.name;

show tables like 'ads_*';
select * from ads_gmv_daycount;
select * from ads_uv_daycount;
select * from ads_order_by_province limit 5;
select * from ads_sku_top10 limit 5;
select * from ads_category1_sale;
