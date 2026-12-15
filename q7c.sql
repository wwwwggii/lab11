use gmall;
select id, out_trade_no, order_id, user_id, total_amount, payment_time from dwd_payment_info limit 5;
select id, user_id, sku_id, sku_num, create_time from dwd_cart_info limit 5;
select id, user_id, sku_id, order_id, create_time from dwd_comment_info limit 5;
select count(*) as payment_cnt from dwd_payment_info;
select count(*) as order_detail_cnt from dwd_order_detail;
