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
cat > ~/.hiverc <<'EOF'
use gmall;
SET mapreduce.reduce.memory.mb=4096;
SET mapreduce.map.memory.mb=4096;
set hive.exec.mode.local.auto=true;
EOF
mv ~/.hiverc ~/.hiverc.bak
schematool -dbType mysql -initSchema
hive -e "create database if not exists gmall;"
mv ~/.hiverc.bak ~/.hiverc

echo "===== 3 download and upload ods ====="
wget -q http://10.90.3.2/LMS/Project/shucang/ods.zip
ls -lh ~/ods.zip
unzip -o -q ods.zip
hdfs dfs -rm -r -f /tmp/export_db_export >/dev/null 2>&1
hdfs dfs -mkdir -p /tmp/export_db_export
for d in ~/export_db_export/*; do hdfs dfs -put -f "$d" /tmp/export_db_export/ ; done
hdfs dfs -ls /tmp/export_db_export | head -5

echo "===== 4 import ods tables ====="
hive -f ~/import.hql
echo "===== 5 show tables ====="
hive -e "use gmall; show tables;"
echo "BOOTDONE"
