use gmall;

set mapreduce.framework.name=local;

set hive.exec.mode.local.auto=true;

show tables like 'dwd_fact_*';

select 'dwd_fact_payment_info' as tbl, count(*) as cnt from dwd_fact_payment_info where dt='2021-01-25';

select 'dwd_fact_order_refund_info' as tbl, count(*) as cnt from dwd_fact_order_refund_info where dt='2021-01-25';

select 'dwd_fact_comment_info' as tbl, count(*) as cnt from dwd_fact_comment_info where dt='2021-01-25';

select 'dwd_fact_order_detail' as tbl, count(*) as cnt from dwd_fact_order_detail where dt='2021-01-25';

select 'dwd_fact_cart_info' as tbl, count(*) as cnt from dwd_fact_cart_info where dt='2021-01-25';

select 'dwd_fact_favor_info' as tbl, count(*) as cnt from dwd_fact_favor_info where dt='2021-01-25';

select 'dwd_fact_coupon_use' as tbl, count(*) as cnt from dwd_fact_coupon_use where dt='2021-01-25';

select 'dwd_fact_order_info' as tbl, count(*) as cnt from dwd_fact_order_info where dt='2021-01-25';

select * from dwd_fact_payment_info where dt='2021-01-25' limit 2;

select * from dwd_fact_order_detail where dt='2021-01-25' limit 2;

select * from dwd_fact_order_info where dt='2021-01-25' limit 2;

select * from dwd_fact_coupon_use where dt='2021-01-25' limit 2;
