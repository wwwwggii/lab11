set mapreduce.framework.name=local;
set hive.exec.mode.local.auto=true;
use gmall;

drop table if exists dwd_start_log;
create external table dwd_start_log(
  area_code string, brand string, channel string, model string, mid_id string, os string, user_id string, version_code string,
  entry string, loading_time bigint, open_ad_id string, open_ad_ms bigint, open_ad_skip_ms bigint, ts bigint
) partitioned by (dt string) stored as parquet location '/warehouse/gmall/dwd/dwd_start_log/';

drop table if exists dwd_page_log;
create external table dwd_page_log(
  area_code string, brand string, channel string, model string, mid_id string, os string, user_id string, version_code string,
  during_time bigint, page_item string, page_item_type string, last_page_id string, page_id string, source_type string, ts bigint
) partitioned by (dt string) stored as parquet location '/warehouse/gmall/dwd/dwd_page_log/';

drop table if exists dwd_action_log;
create external table dwd_action_log(
  area_code string, brand string, channel string, model string, mid_id string, os string, user_id string, version_code string,
  page_id string, source_type string, action_id string, action_item string, action_item_type string, ts bigint
) partitioned by (dt string) stored as parquet location '/warehouse/gmall/dwd/dwd_action_log/';

drop table if exists dwd_display_log;
create external table dwd_display_log(
  area_code string, brand string, channel string, model string, mid_id string, os string, user_id string, version_code string,
  display_type string, display_item string, display_item_type string, display_order bigint, display_pos_id string, page_id string, ts bigint
) partitioned by (dt string) stored as parquet location '/warehouse/gmall/dwd/dwd_display_log/';

drop table if exists dwd_error_log;
create external table dwd_error_log(
  area_code string, brand string, channel string, model string, mid_id string, os string, user_id string, version_code string,
  page_item string, page_item_type string, last_page_id string, page_id string, source_type string,
  entry string, loading_time string, open_ad_id string, open_ad_ms string, open_ad_skip_ms string,
  actions string, displays string, ts string, error_code string, error_msg string
) partitioned by (dt string) stored as parquet location '/warehouse/gmall/dwd/dwd_error_log/';

insert overwrite table dwd_start_log partition(dt='2021-01-26')
select
  get_json_object(line,'$.common.ar'), get_json_object(line,'$.common.ba'), get_json_object(line,'$.common.ch'), get_json_object(line,'$.common.md'),
  get_json_object(line,'$.common.mid'), get_json_object(line,'$.common.os'), get_json_object(line,'$.common.uid'), get_json_object(line,'$.common.vc'),
  get_json_object(line,'$.start.entry'), get_json_object(line,'$.start.loadingTime'), get_json_object(line,'$.start.openAdId'),
  get_json_object(line,'$.start.openAdMs'), get_json_object(line,'$.start.openAdSkipMs'), get_json_object(line,'$.ts')
from ods_log
where dt='2021-01-26' and get_json_object(line,'$.start') is not null;

insert overwrite table dwd_page_log partition(dt='2021-01-26')
select
  get_json_object(line,'$.common.ar'), get_json_object(line,'$.common.ba'), get_json_object(line,'$.common.ch'), get_json_object(line,'$.common.md'),
  get_json_object(line,'$.common.mid'), get_json_object(line,'$.common.os'), get_json_object(line,'$.common.uid'), get_json_object(line,'$.common.vc'),
  get_json_object(line,'$.page.during_time'), get_json_object(line,'$.page.item'), get_json_object(line,'$.page.item_type'),
  get_json_object(line,'$.page.last_page_id'), get_json_object(line,'$.page.page_id'), get_json_object(line,'$.page.sourceType'),
  get_json_object(line,'$.ts')
from ods_log
where dt='2021-01-26' and get_json_object(line,'$.page') is not null;

insert overwrite table dwd_action_log partition(dt='2021-01-26')
select
  get_json_object(line,'$.common.ar'), get_json_object(line,'$.common.ba'), get_json_object(line,'$.common.ch'), get_json_object(line,'$.common.md'),
  get_json_object(line,'$.common.mid'), get_json_object(line,'$.common.os'), get_json_object(line,'$.common.uid'), get_json_object(line,'$.common.vc'),
  get_json_object(line,'$.page.page_id'), get_json_object(line,'$.page.sourceType'),
  get_json_object(act,'$.action_id'), get_json_object(act,'$.item'), get_json_object(act,'$.item_type'), get_json_object(act,'$.ts')
from (
  select line, concat('{', a, '}') as act
  from ods_log
  lateral view explode(split(regexp_replace(get_json_object(line,'$.actions'), '^\\[|\\]$', ''), '\\},\\{')) t as a
  where dt='2021-01-26' and get_json_object(line,'$.actions') is not null
) tmp;

insert overwrite table dwd_display_log partition(dt='2021-01-26')
select
  get_json_object(line,'$.common.ar'), get_json_object(line,'$.common.ba'), get_json_object(line,'$.common.ch'), get_json_object(line,'$.common.md'),
  get_json_object(line,'$.common.mid'), get_json_object(line,'$.common.os'), get_json_object(line,'$.common.uid'), get_json_object(line,'$.common.vc'),
  get_json_object(dsp,'$.displayType'), get_json_object(dsp,'$.item'), get_json_object(dsp,'$.item_type'),
  get_json_object(dsp,'$.order'), get_json_object(dsp,'$.pos_id'), get_json_object(line,'$.page.page_id'), get_json_object(line,'$.ts')
from (
  select line, concat('{', d, '}') as dsp
  from ods_log
  lateral view explode(split(regexp_replace(get_json_object(line,'$.displays'), '^\\[|\\]$', ''), '\\},\\{')) t as d
  where dt='2021-01-26' and get_json_object(line,'$.displays') is not null
) tmp;

insert overwrite table dwd_error_log partition(dt='2021-01-26')
select
  get_json_object(line,'$.common.ar'), get_json_object(line,'$.common.ba'), get_json_object(line,'$.common.ch'), get_json_object(line,'$.common.md'),
  get_json_object(line,'$.common.mid'), get_json_object(line,'$.common.os'), get_json_object(line,'$.common.uid'), get_json_object(line,'$.common.vc'),
  get_json_object(line,'$.page.item'), get_json_object(line,'$.page.item_type'), get_json_object(line,'$.page.last_page_id'),
  get_json_object(line,'$.page.page_id'), get_json_object(line,'$.page.sourceType'),
  get_json_object(line,'$.start.entry'), get_json_object(line,'$.start.loading_time'), get_json_object(line,'$.start.open_ad_id'),
  get_json_object(line,'$.start.open_ad_ms'), get_json_object(line,'$.start.open_ad_skip_ms'),
  get_json_object(line,'$.actions'), get_json_object(line,'$.displays'), get_json_object(line,'$.ts'),
  get_json_object(line,'$.err.error_code'), get_json_object(line,'$.err.msg')
from ods_log
where dt='2021-01-26' and get_json_object(line,'$.err') is not null;

select 'dwd_start_log' as tbl, count(*) as cnt from dwd_start_log where dt='2021-01-26'
union all select 'dwd_page_log', count(*) from dwd_page_log where dt='2021-01-26'
union all select 'dwd_action_log', count(*) from dwd_action_log where dt='2021-01-26'
union all select 'dwd_display_log', count(*) from dwd_display_log where dt='2021-01-26'
union all select 'dwd_error_log', count(*) from dwd_error_log where dt='2021-01-26';
select * from dwd_start_log where dt='2021-01-26' limit 3;
select * from dwd_page_log where dt='2021-01-26' limit 3;
select * from dwd_action_log where dt='2021-01-26' limit 3;
select * from dwd_display_log where dt='2021-01-26' limit 3;
select * from dwd_error_log where dt='2021-01-26' limit 3;
