#!/bin/bash

dir_sondes="/home/uapv2503772/projet/sondes"
dir_logs="/home/uapv2503772/projet/logs"
dir_graphs="/home/uapv2503772/projet/graphs"
dir_conf="/home/uapv2503772/projet/conf"

for sonde in "$dir_sondes"/*; do
    output=$("$sonde")
    type=$(echo "$output" | grep '<type>' | cut -d'>' -f2 | cut -d'<' -f1)
    date=$(echo "$output" | grep '<date>' | cut -d'>' -f2 | cut -d'<' -f1)
    value=$(echo "$output" | grep '<value>' | cut -d'>' -f2 | cut -d'<' -f1)
    echo "$output" >> "$dir_logs/logs_${type}.xml"
    log_file="$dir_logs/logs_${type}.xml"
    nb_logs=$(grep -c '<probe>' "$log_file")
    if [ "$nb_logs" -gt 50 ]; then
        sed -i '1,/<\/probe>/d' "$log_file"
    fi

    rrd_file="$dir_logs/${type}.rrd"
    if [ ! -f "$rrd_file" ]; then
        rrdtool create "$rrd_file" --step 60 DS:metric:GAUGE:600:0:100 RRA:AVERAGE:0.5:1:1440
    fi
    rrdtool update "$rrd_file" "$date:$value"

    graph_file="$dir_graphs/${type}.png"
    rrdtool graph "$graph_file" \
    --start -1h \
    --title "Sonde : ${type}" \
    --vertical-label "Valeur" \
    --width 600 --height 200 \
    --slope-mode \
    DEF:ma_donnee="$rrd_file":metric:AVERAGE \
    LINE2:ma_donnee#FF0000:"${type}" \
    GPRINT:ma_donnee:LAST:"Actuel\: %5.2lf" \
    GPRINT:ma_donnee:AVERAGE:"Moyenne\: %5.2lf" \
    GPRINT:ma_donnee:MAX:"Max\: %5.2lf"

    conf_file="$dir_conf/${type}.cf"
    if [ -f "$conf_file" ]; then
        seuil=$(cat "$conf_file")
        is_alert=$(echo "$value >= $seuil" | bc)
        if [ "$is_alert" -eq 1 ]; then
            echo "ALERTE: La sonde ${type} a atteint ${value} (Seuil: ${seuil})." | mail -s "Alerte sonde ${type}" -A "$graph_file" rahmoun.ilyas84@gmail.com
        fi
    fi
done
