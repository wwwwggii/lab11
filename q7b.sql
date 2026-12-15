use gmall;
select id, name, user_level, create_time from dwd_user_info limit 5;
select id, sku_name, category3_id from dwd_sku_info limit 5;
select id, order_id, sku_id, sku_num, order_price from dwd_order_detail limit 5;
select id, out_trade_no, order_id, user_id, payment_amount, payment_time from dwd_payment_info limit 5;
select id, user_id, sku_id, sku_num from dwd_cart_info limit 5;
select id, user_id, sku_id, order_id from dwd_comment_info limit 5;
