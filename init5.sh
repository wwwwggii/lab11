#!/bin/bash
cd ~
sed -i 's#/tmp/export_db_export/#/tmp/#g' ~/import.hql
head -2 ~/import.hql
hive -f ~/import.hql
hive -e "use gmall; show tables;"
echo "IMPORTDONE5"
