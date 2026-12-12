#!/bin/sh
# Ejecuta todos los juegos de prueba y guarda la salida original de CLIPS.
# Uso (desde la carpeta pruebas/): sh ejecutar.sh
# Necesita el ejecutable de CLIPS en el PATH con el nombre 'clips'.
cd "$(dirname "$0")/../clips" || exit 1
for f in ../pruebas/caso*.txt; do
   n=$(basename "$f" .txt | sed 's/caso//')
   cat run.clp "$f" | clips > "../pruebas/salida$n.txt" 2>&1
   echo "caso$n -> salida$n.txt"
done
