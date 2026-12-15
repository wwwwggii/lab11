use gmall;
desc ods_log;
show partitions ods_log;
select count(*) as cnt from ods_log where dt='2021-01-26';
show functions like '*json*';
