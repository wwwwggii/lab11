#!/bin/bash
cd ~
schematool -dbType mysql -initSchema
hive -f ~/import.hql
echo "IMPORTDONE"
hive -e "use gmall; show tables;"
