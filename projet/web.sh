#!/bin/bash

dir_parc="/home/uapv2503772/projet/parc"
html_file="/home/uapv2503772/projet/index.html"

echo '<!DOCTYPE html>' > "$html_file"
echo '<html lang="fr">' >> "$html_file"
echo '<head>' >> "$html_file"
echo '<meta charset="UTF-8">' >> "$html_file"
echo '<title>Mon parc informatique</title>' >> "$html_file"
echo '</head>' >> "$html_file"
echo '<body>' >> "$html_file"
echo '<h1>État du parc</h1>' >> "$html_file"

for machine_dir in "$dir_parc"/*; do
    if [ -d "$machine_dir" ]; then
        nom_machine=$(basename "$machine_dir")
        echo '<div>' >> "$html_file"
        echo "<h2>Machine : $nom_machine</h2>" >> "$html_file"
        echo '<div>' >> "$html_file"
        for graph_file in "$machine_dir/graphs"/*.png; do
            if [ -f "$graph_file" ]; then
                type=$(basename "$graph_file" .png)
                chemin_img="parc/$nom_machine/graphs/$(basename "$graph_file")"
                echo '<div>' >> "$html_file"
                echo "<h3>Sonde $type</h3>" >> "$html_file"
                echo "<img src=\"$chemin_img\">" >> "$html_file"
                echo '</div>' >> "$html_file"
            fi
        done
        echo '</div>' >> "$html_file"
        echo '</div>' >> "$html_file"
    fi
done

echo '</body>' >> "$html_file"
echo '</html>' >> "$html_file"

scp "$html_file" uapv2503772@pedago.univ-avignon.fr:~/Donnees_itinerantes_depuis_serveur_pedagogique/public_html/AMS/
scp -r "$dir_parc" uapv2503772@pedago.univ-avignon.fr:~/Donnees_itinerantes_depuis_serveur_pedagogique/public_html/AMS/
