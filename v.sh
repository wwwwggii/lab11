#!/bin/bash
export JAVA_HOME=/home/ubuntu/jdk
export HADOOP_HOME=/home/ubuntu/hadoop
export PATH=$PATH:$JAVA_HOME/bin:$HADOOP_HOME/bin:$HADOOP_HOME/sbin
cd ~
case "$1" in
 a)
  echo "[1] hostname"; hostname
  echo "[2] /etc/hosts"; tail -4 /etc/hosts
  echo "[3] passwordless ssh test"; ssh slave1 hostname; ssh slave2 hostname
  echo "[4] java"; java -version 2>&1 | head -2
  echo "[5] hadoop"; hadoop version | head -1
  echo "[6] web ui: http://master:9870"
  ;;
 b)
  cd ~/hadoop/etc/hadoop
  for f in core-site.xml hdfs-site.xml yarn-site.xml mapred-site.xml; do
    echo "== $f =="
    grep -E "<name>|<value>" $f | sed 's/^ *//'
  done
  echo "== workers =="; cat workers
  ;;
 c)
  echo "[format namenode]"
  grep -E "successfully formatted|Storage directory" ~/h3.log | head -2
  echo "[start cluster]"
  grep -E "Starting |ERROR" ~/h3.log | head -10
  ;;
esac
