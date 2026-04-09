#!/bin/bash

total=$(grep 'MemTotal' /proc/meminfo | grep -o '[0-9]\+')
available=$(grep 'MemAvailable' /proc/meminfo | grep -o '[0-9]\+')
ram_usage=$((100*(total-available)/total))
date=$(date +%s)

echo "<probe>
<type>ram</type>
<date>$date</date>
<value>$ram_usage</value>
</probe>"
