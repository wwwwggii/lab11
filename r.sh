#!/bin/bash
# hadoop fully-distributed setup (part 2) - run on master after r.sh prerequisites (jdk, .bashrc, sshpass)
PW=123456
exec > >(tee ~/h2.log) 2>&1

echo "===== A hostname and ssh test ====="
hostname
ssh -o StrictHostKeyChecking=no slave1 hostname
ssh -o StrictHostKeyChecking=no slave2 hostname

echo "===== B download hadoop ====="
cd ~
if [ ! -f hadoop-3.3.5.tar.gz ]; then
  wget -q http://10.90.3.2/DevKit/HadoopKit/hadoop-3.3.5.tar.gz
fi
ls -lh ~/hadoop-3.3.5.tar.gz

echo "===== C extract and symlink ====="
tar -zxf hadoop-3.3.5.tar.gz
ln -sfn hadoop-3.3.5 hadoop
ls -ld ~/jdk ~/hadoop

echo "===== D env ====="
grep -q "HADOOP_HOME=/home/ubuntu/hadoop" ~/.bashrc || cat >> ~/.bashrc <<'EOF'
export JAVA_HOME=/home/ubuntu/jdk
export PATH=$PATH:$JAVA_HOME/bin
export HADOOP_HOME=/home/ubuntu/hadoop
export PATH=$PATH:$HADOOP_HOME/bin:$HADOOP_HOME/sbin
EOF
source ~/.bashrc
java -version 2>&1 | head -2
hadoop version | head -2

echo "===== E config files ====="
cd ~/hadoop/etc/hadoop
grep -q "JAVA_HOME" hadoop-env.sh || echo 'export JAVA_HOME=/home/ubuntu/jdk' >> hadoop-env.sh
grep -q "JAVA_HOME" yarn-env.sh || echo 'export JAVA_HOME=/home/ubuntu/jdk' >> yarn-env.sh
cat > core-site.xml <<'EOF'
<?xml version="1.0" encoding="UTF-8"?>
<configuration>
  <property>
    <name>fs.defaultFS</name>
    <value>hdfs://master:9000</value>
  </property>
  <property>
    <name>hadoop.tmp.dir</name>
    <value>/home/ubuntu/hadoop_data</value>
  </property>
</configuration>
EOF
cat > hdfs-site.xml <<'EOF'
<?xml version="1.0" encoding="UTF-8"?>
<configuration>
  <property>
    <name>dfs.replication</name>
    <value>3</value>
  </property>
  <property>
    <name>dfs.namenode.name.dir</name>
    <value>/home/ubuntu/hadoop_data/name</value>
  </property>
  <property>
    <name>dfs.datanode.data.dir</name>
    <value>/home/ubuntu/hadoop_data/data</value>
  </property>
  <property>
    <name>dfs.namenode.http-address</name>
    <value>master:9870</value>
  </property>
  <property>
    <name>dfs.namenode.secondary.http-address</name>
    <value>slave1:9890</value>
  </property>
</configuration>
EOF
cat > yarn-site.xml <<'EOF'
<?xml version="1.0" encoding="UTF-8"?>
<configuration>
  <property>
    <name>yarn.nodemanager.aux-services</name>
    <value>mapreduce_shuffle</value>
  </property>
  <property>
    <name>yarn.resourcemanager.hostname</name>
    <value>master</value>
  </property>
</configuration>
EOF
cat > mapred-site.xml <<'EOF'
<?xml version="1.0" encoding="UTF-8"?>
<configuration>
  <property>
    <name>mapreduce.framework.name</name>
    <value>yarn</value>
  </property>
  <property>
    <name>mapreduce.jobhistory.address</name>
    <value>master:10020</value>
  </property>
  <property>
    <name>yarn.app.mapreduce.am.env</name>
    <value>HADOOP_MAPRED_HOME=${HADOOP_HOME}</value>
  </property>
  <property>
    <name>mapreduce.map.env</name>
    <value>HADOOP_MAPRED_HOME=${HADOOP_HOME}</value>
  </property>
  <property>
    <name>mapreduce.reduce.env</name>
    <value>HADOOP_MAPRED_HOME=${HADOOP_HOME}</value>
  </property>
</configuration>
EOF
printf "master\nslave1\nslave2\n" > workers
ls -l core-site.xml hdfs-site.xml yarn-site.xml mapred-site.xml workers

echo "===== F copy to slaves ====="
for h in slave1 slave2; do
  ssh -o StrictHostKeyChecking=no $h 'rm -rf ~/hadoop ~/hadoop-3.3.5'
  scp -q -r ~/hadoop-3.3.5 $h:/home/ubuntu/
  scp -q ~/.bashrc $h:/home/ubuntu/.bashrc
  ssh -o StrictHostKeyChecking=no $h "ln -sfn hadoop-3.3.5 ~/hadoop; source ~/.bashrc; java -version 2>&1 | head -1; hadoop version | head -1"
done

echo "===== G format namenode ====="
source ~/.bashrc
hdfs namenode -format -force 2>&1 | grep -E "Storage directory|successfully|FORMATTED|ERROR" | head -5

echo "===== H start cluster ====="
start-all.sh

echo "===== I jps on three nodes ====="
sleep 15
echo "--- master ---"
jps
echo "--- slave1 ---"
ssh -o StrictHostKeyChecking=no slave1 'source ~/.bashrc; jps'
echo "--- slave2 ---"
ssh -o StrictHostKeyChecking=no slave2 'source ~/.bashrc; jps'

echo "===== J hdfs test ====="
cd ~
touch 1.txt
hdfs dfs -mkdir -p /input
hdfs dfs -put -f 1.txt /input
hdfs dfs -ls /input
echo "ALLDONE2"
