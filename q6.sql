set hive.exec.mode.local.auto=true;
set mapreduce.job.reduces=1;
use gmall;
select 'dwd_start_log' as tbl, count(*) as cnt from dwd_start_log where dt='2021-01-26'
union all select 'dwd_page_log', count(*) from dwd_page_log where dt='2021-01-26'
union all select 'dwd_action_log', count(*) from dwd_action_log where dt='2021-01-26'
union all select 'dwd_display_log', count(*) from dwd_display_log where dt='2021-01-26'
union all select 'dwd_error_log', count(*) from dwd_error_log where dt='2021-01-26';
select area_code,brand,channel,model,mid_id,os,user_id,version_code,entry,loading_time,ts from dwd_start_log where dt='2021-01-26' limit 5;
