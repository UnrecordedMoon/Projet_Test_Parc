#!/bin/bash

file_logs="/home/uapv2503772/projet/logs/logs_alerts.xml"
data=$(curl -s "https://www.cert.ssi.gouv.fr/alerte/feed/" | sed 's/></>\n</g')

l_start=$(echo "$data" | grep -n "<item>" | tail -n1 | cut -d: -f1)
l_end=$(echo "$data" | grep -n "</item>" | tail -n1 | cut -d: -f1)
l_nb=$((l_end - l_start + 1))
item=$(echo "$data" | head -n "$l_end" | tail -n "$l_nb")

title=$(echo "$item" | grep '<title>' | cut -d'>' -f2 | cut -d'<' -f1)
link=$(echo "$item" | grep '<link>' | cut -d'>' -f2 | cut -d'<' -f1)
description=$(echo "$item" | grep '<description>' | cut -d'>' -f2 | cut -d'<' -f1)

if [ -f "$file_logs" ] && grep -q "<title>$title</title>" "$file_logs"; then
    exit 0
fi

date=$(date +%s)
xml_output="<alert>
<date>$date</date>
<title>$title</title>
<link>$link</link>
<description>$description</description>
</alert>"

echo "$xml_output" >> "$file_logs"

nb_alertes=$(grep -c '<alert>' "$file_logs")

if [ "$nb_alertes" -gt 8 ]; then
    sed -i '1,/<\/alert>/d' "$file_logs"
fi
