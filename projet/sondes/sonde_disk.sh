#!/bin/bash

disk_usage=$(df --output=pcent / | tail -n1 | sed 's/%//' | sed 's/ //')
date=$(date +%s)

echo "<probe>
<type>disk</type>
<date>$date</date>
<value>$disk_usage</value>
</probe>"
