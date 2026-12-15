#!/bin/bash
cd ~
mv ~/.hiverc ~/.hiverc.bak 2>/dev/null
hive -e "create database if not exists gmall;"
mv ~/.hiverc.bak ~/.hiverc 2>/dev/null
hive -f ~/import.hql
hive -e "use gmall; show tables;"
echo "IMPORTDONE4"
