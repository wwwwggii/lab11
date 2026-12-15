#!/bin/bash
cd ~
hive -e "create database if not exists gmall;"
hive -f ~/import.hql
hive -e "use gmall; show tables;"
echo "IMPORTDONE3"
