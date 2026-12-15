#!/bin/bash
# format namenode, start cluster, verify (part 3)
export JAVA_HOME=/home/ubuntu/jdk
export HADOOP_HOME=/home/ubuntu/hadoop
export PATH=$PATH:$JAVA_HOME/bin:$HADOOP_HOME/bin:$HADOOP_HOME/sbin
exec > >(tee ~/h3.log) 2>&1

echo "===== versions ====="
java -version 2>&1 | head -2
hadoop version | head -2

echo "===== G format namenode ====="
hdfs namenode -format -force 2>&1 | grep -E "Storage directory|successfully|FORMATTED|ERROR" | head -5

echo "===== H start cluster ====="
start-all.sh

echo "===== I jps on three nodes ====="
sleep 18
echo "--- master ---"
jps
echo "--- slave1 ---"
ssh -o StrictHostKeyChecking=no slave1 'export JAVA_HOME=/home/ubuntu/jdk; export PATH=$PATH:$JAVA_HOME/bin:/home/ubuntu/hadoop/bin:/home/ubuntu/hadoop/sbin; jps'
echo "--- slave2 ---"
ssh -o StrictHostKeyChecking=no slave2 'export JAVA_HOME=/home/ubuntu/jdk; export PATH=$PATH:$JAVA_HOME/bin:/home/ubuntu/hadoop/bin:/home/ubuntu/hadoop/sbin; jps'

echo "===== J hdfs test ====="
cd ~
touch 1.txt
hdfs dfs -mkdir -p /input
hdfs dfs -put -f 1.txt /input
hdfs dfs -ls /input
echo "ALLDONE3"
