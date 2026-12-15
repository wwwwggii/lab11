#!/bin/bash
# fix JAVA_HOME in hadoop-env.sh on all nodes, then start cluster and verify
export JAVA_HOME=/home/ubuntu/jdk
export HADOOP_HOME=/home/ubuntu/hadoop
export PATH=$PATH:$JAVA_HOME/bin:$HADOOP_HOME/bin:$HADOOP_HOME/sbin
exec > >(tee ~/h4.log) 2>&1

echo "===== fix hadoop-env.sh ====="
echo 'export JAVA_HOME=/home/ubuntu/jdk' >> ~/hadoop/etc/hadoop/hadoop-env.sh
echo 'export JAVA_HOME=/home/ubuntu/jdk' >> ~/hadoop/etc/hadoop/yarn-env.sh
for h in slave1 slave2; do
  ssh -o StrictHostKeyChecking=no $h "echo 'export JAVA_HOME=/home/ubuntu/jdk' >> ~/hadoop/etc/hadoop/hadoop-env.sh; echo 'export JAVA_HOME=/home/ubuntu/jdk' >> ~/hadoop/etc/hadoop/yarn-env.sh"
done
tail -2 ~/hadoop/etc/hadoop/hadoop-env.sh

echo "===== H start cluster ====="
start-all.sh

echo "===== I jps on three nodes ====="
sleep 20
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
echo "ALLDONE4"
