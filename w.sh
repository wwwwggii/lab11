#!/bin/bash
cd ~
echo "[format namenode]"
grep -E "successfully formatted" ~/h3.log | head -1
echo "[start cluster]"
grep -E "^Starting " ~/h4.log | head -8
echo "[daemon check]"
grep -E "ERROR" ~/h4.log | head -1
jps | head -6
