#!/bin/bash

dir_parc="/home/uapv2503772/projet/parc"

for machine_dir in "$dir_parc"/*; do
    if [ -d "$machine_dir" ]; then
        nom_machine=$(basename "$machine_dir")
        local_logs_dir="$machine_dir/logs"
        machine_graphs_dir="$machine_dir/graphs"
        mkdir -p "$local_logs_dir"
        mkdir -p "$machine_graphs_dir"
        scp -q -r "uapv2503772@${nom_machine}:/home/uapv2503772/projet/logs/*" "$local_logs_dir/"
        for rrd_file in "$local_logs_dir"/*.rrd; do
            if [ -f "$rrd_file" ]; then
                type=$(basename "$rrd_file" .rrd)
                graph_file="$machine_graphs_dir/${type}.png"
                rrdtool graph "$graph_file" \
                --start -1h \
                --title "Sonde : ${type} (${nom_machine})" \
                --vertical-label "Valeur" \
                --width 600 --height 200 \
                --slope-mode \
                DEF:ma_donnee="$rrd_file":metric:AVERAGE \
                LINE2:ma_donnee#0000FF:"${type}" \
                GPRINT:ma_donnee:LAST:"Actuel\: %5.2lf" \
                GPRINT:ma_donnee:AVERAGE:"Moyenne\: %5.2lf" \
                GPRINT:ma_donnee:MAX:"Max\: %5.2lf"
            fi
        done
    fi
done
