use gmall;
select id, final_total_amount, order_status, user_id, create_time from dwd_order_info limit 5;
select count(*) as order_cnt from dwd_order_info;
select id, user_id, login_name, user_level from dwd_user_info limit 5;
select id, sku_name, category3_id from dwd_sku_info limit 5;
select id, order_id, sku_id, sku_num, order_price from dwd_order_detail limit 5;
select id, out_trade_no, order_id, user_id, total_amount from dwd_payment_info limit 5;
