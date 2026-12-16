#!/bin/bash
export JAVA_HOME=$(dirname $(dirname $(readlink -f $(which java))))
export HADOOP_HOME=/opt/hadoop
export HIVE_HOME=/opt/hive
export PATH=$PATH:$JAVA_HOME/bin:$HADOOP_HOME/bin:$HADOOP_HOME/sbin:$HIVE_HOME/bin
cd ~
echo "===== 1 start hadoop ====="
hadoop namenode -format -force >/dev/null 2>&1
start-all.sh >/dev/null 2>&1
sleep 20
jps
echo "===== 2 hiverc + metastore init ====="
cat > ~/.hiverc <<'HIVERCEOF'
use gmall;
SET mapreduce.reduce.memory.mb=4096;
SET mapreduce.map.memory.mb=4096;
set hive.exec.mode.local.auto=true;
HIVERCEOF
mv ~/.hiverc ~/.hiverc.bak
schematool -dbType mysql -initSchema >/tmp/schema.log 2>&1
hive -e "create database if not exists gmall;"
mv ~/.hiverc.bak ~/.hiverc
echo "===== 3 download and upload ods ====="
wget -q http://10.90.3.2/LMS/Project/shucang/ods.zip
unzip -o -q ods.zip
hdfs dfs -rm -r -f /tmp/export_db_export >/dev/null 2>&1
hdfs dfs -mkdir -p /tmp/export_db_export
for d in ~/export_db_export/*; do hdfs dfs -put -f "$d" /tmp/export_db_export/ ; done
echo "===== 4 import ods tables ====="
hive -f ~/import.hql >/tmp/import.log 2>&1
echo "===== 5 upload gmall.jar & create function ====="
wget -q http://10.90.3.2/LMS/Project/shucang/gmall.jar
hdfs dfs -mkdir -p /user/hive/jars
hdfs dfs -put -f gmall.jar /user/hive/jars/
hive -e "use gmall; create function explode_json_array as 'com.sugonedu.gmall.hive.udtf.ExplodeJSONArray' using jar 'hdfs://localhost:8020/user/hive/jars/gmall.jar';"
echo "===== 6 run k6.sql ====="
hive -f k6.sql > /tmp/k6_out.txt 2>&1
echo "K6DONE rc=$?"
tail -5 /tmp/k6_out.txt
