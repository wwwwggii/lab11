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
SET mapreduce.reduce.memory.mb=2048;
SET mapreduce.map.memory.mb=2048;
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
hive -f ~/import.hql >/tmp/import.log 2>&1
echo "===== 4 create dwd tables ====="
hive -f k7.sql >/tmp/k7_ddl.log 2>&1
echo "===== 5 run ods_to_dwd_db.sh ====="
sed -i 's/\r$//' ods2.sh
chmod +x ods2.sh
./ods2.sh first 2021-01-25 >/tmp/k7_out.txt 2>&1
echo "K7DONE rc=$?"
echo "===== 6 verify ====="
hive -f k7v.sql >/tmp/k7_ver.txt 2>&1
echo "K7VER rc=$?"
grep -E "dwd_fact|Time taken" /tmp/k7_ver.txt | head -20
