#!/bin/bash
# Corre Prophet sobre un escenario dentro de la imagen Docker rshariffdeen/prophet.
#
# uso: ./scripts/correr.sh <escenario> <nombre-corrida> [flags de prophet...]
#
# ejemplos:
#   ./scripts/correr.sh off-by-one  off-by-one  -consider-all -first-n-loc 200 -feature-para /prophet-gpl/crawler/para-all.out
#   ./scripts/correr.sh bresenham   bresenham   -cpp -consider-all -first-n-loc 200 -feature-para /prophet-gpl/crawler/para-all.out
#   ./scripts/correr.sh inih        inih-sin-modelo -first-n-loc 200
#   ./scripts/correr.sh inih        inih-modelo -first-n-loc 200 -feature-para /prophet-gpl/crawler/para-all.out
#
# Los resultados quedan en corridas/<nombre-corrida>/ (ver scripts/en-contenedor.sh).
# El contenedor corre aislado: sin red, con los escenarios y scripts en solo lectura,
# y solo corridas/ montada con escritura.

set -eu
if [ $# -lt 2 ]; then
    sed -n '2,14p' "$0" | sed 's/^# \{0,1\}//'
    exit 1
fi
RAIZ="$(cd "$(dirname "$0")/.." && pwd)"
mkdir -p "$RAIZ/corridas"

docker run --rm --platform linux/amd64 --network none \
    -v "$RAIZ/escenarios:/escenarios:ro" \
    -v "$RAIZ/scripts:/scripts:ro" \
    -v "$RAIZ/corridas:/resultados" \
    rshariffdeen/prophet bash /scripts/en-contenedor.sh "$@"
