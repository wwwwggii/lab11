#!/bin/bash
# gmall 数仓实验：初始化 .hiverc + 导入 ods 前置数据
export JAVA_HOME=/opt/jdk
export HADOOP_HOME=/opt/hadoop
export HIVE_HOME=/opt/hive
export PATH=$PATH:$JAVA_HOME/bin:$HADOOP_HOME/bin:$HADOOP_HOME/sbin:$HIVE_HOME/bin
cd ~
cat > ~/.hiverc <<'EOF'
use gmall;
SET mapreduce.reduce.memory.mb=4096;
SET mapreduce.map.memory.mb=4096;
EOF
wget -q http://10.90.3.2/LMS/Project/shucang/ods.zip
ls -lh ~/ods.zip
unzip -o -q ods.zip
ls ~
hdfs dfs -rm -r -f /tmp/export_db_export
hdfs dfs -put ~/export_db_export /tmp
hive -f ~/import.hql
echo "INITDONE"
