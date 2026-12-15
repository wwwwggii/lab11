#!/bin/bash
# Hadoop fully distributed install on master (calls slaves over ssh after passwordless setup)
PW=123456
M=10.233.90.247
S1=10.233.90.168
S2=10.233.90.138
exec > >(tee ~/h.log) 2>&1

echo "===== STEP 1 hostname and hosts ====="
echo "$PW" | sudo -S -p '' hostname master
printf "%s master\n%s slave1\n%s slave2\n" "$M" "$S1" "$S2" > /tmp/hosts.add
grep -q "slave1" /etc/hosts || echo "$PW" | sudo -S -p '' sh -c 'cat /tmp/hosts.add >> /etc/hosts'
tail -4 /etc/hosts

echo "===== STEP 2 sshpass and ssh key ====="
if ! which sshpass >/dev/null 2>&1 || [ ! -f /usr/sbin/sshd ]; then
  echo "$PW" | sudo -S -p '' apt-get update
  echo "$PW" | sudo -S -p '' apt-get install -y sshpass openssh-server
  echo "$PW" | sudo -S -p '' service ssh restart
fi
[ -f ~/.ssh/id_rsa ] || ssh-keygen -t rsa -N "" -f ~/.ssh/id_rsa -q
export SSHPASS=$PW
for h in master slave1 slave2; do
  sshpass -e ssh-copy-id -o StrictHostKeyChecking=no ubuntu@$h >/dev/null 2>&1 && echo "key copied to $h"
done

echo "===== STEP 3 ssh test ====="
ssh -o StrictHostKeyChecking=no slave1 hostname
ssh -o StrictHostKeyChecking=no slave2 hostname

echo "===== STEP 4 download jdk and hadoop ====="
cd ~
[ -f jdk-8u261-linux-x64.tar.gz ] || wget -q http://10.90.3.2/HUP/Hadoop/jdk-8u261-linux-x64.tar.gz
if [ ! -f hadoop-3.3.5.tar.gz ]; then
  for v in 3.3.5 3.3.6 3.3.4 3.3.2 3.1.3; do
    wget -q http://10.90.3.2/HUP/Hadoop/hadoop-$v.tar.gz && break
  done
fi
ls -lh ~/*.tar.gz

echo "===== STEP 5 extract and symlink ====="
JDKDIR=$(tar -ztf jdk-8u261-linux-x64.tar.gz | head -1 | cut -d/ -f1)
HADTGZ=$(ls ~/hadoop-*.tar.gz | head -1)
HADDIR=$(tar -ztf "$HADTGZ" | head -1 | cut -d/ -f1)
tar -zxf jdk-8u261-linux-x64.tar.gz
tar -zxf "$HADTGZ"
ln -sfn "$JDKDIR" jdk
ln -sfn "$HADDIR" hadoop
ls -ld jdk hadoop

echo "===== STEP 6 env in .bashrc ====="
grep -q "JAVA_HOME=/home/ubuntu/jdk" ~/.bashrc || cat >> ~/.bashrc <<'EOF'
export JAVA_HOME=/home/ubuntu/jdk
export PATH=$PATH:$JAVA_HOME/bin
export HADOOP_HOME=/home/ubuntu/hadoop
export PATH=$PATH:$HADOOP_HOME/bin:$HADOOP_HOME/sbin
EOF
source ~/.bashrc
java -version 2>&1 | head -2
hadoop version | head -2

echo "===== STEP 7 hadoop config files ====="
cd ~/hadoop/etc/hadoop
echo 'export JAVA_HOME=/home/ubuntu/jdk' >> hadoop-env.sh
echo 'export JAVA_HOME=/home/ubuntu/jdk' >> yarn-env.sh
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

echo "===== STEP 8 copy to slaves ====="
for h in slave1 slave2; do
  ssh -o StrictHostKeyChecking=no $h 'rm -rf ~/hadoop ~/jdk ~/hadoop-[0-9]* ~/jdk1.8.0_261'
  scp -q -r ~/"$HADDIR" ~/"$JDKDIR" ~/.bashrc $h:/home/ubuntu/
  ssh -o StrictHostKeyChecking=no $h "ln -sfn $JDKDIR ~/jdk; ln -sfn $HADDIR ~/hadoop; source ~/.bashrc; java -version 2>&1 | head -1; hadoop version | head -1"
done

echo "===== STEP 9 format namenode ====="
source ~/.bashrc
hdfs namenode -format -force 2>&1 | grep -E "Storage directory|successfully|FORMATTED|ERROR" | head -5

echo "===== STEP 10 start cluster ====="
start-all.sh

echo "===== STEP 11 jps on three nodes ====="
sleep 12
echo "--- master ---"
jps
echo "--- slave1 ---"
ssh -o StrictHostKeyChecking=no slave1 'source ~/.bashrc; jps'
echo "--- slave2 ---"
ssh -o StrictHostKeyChecking=no slave2 'source ~/.bashrc; jps'

echo "===== STEP 12 hdfs test ====="
cd ~
touch 1.txt
hdfs dfs -mkdir -p /input
hdfs dfs -put -f 1.txt /input
hdfs dfs -ls /input
echo "ALLDONE"
