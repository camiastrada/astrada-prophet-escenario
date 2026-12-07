#!/bin/bash
# Se ejecuta DENTRO del contenedor rshariffdeen/prophet. Lo invoca scripts/correr.sh.
#
# uso: en-contenedor.sh <escenario> <nombre-corrida> [flags de prophet...]
#
#   <escenario>      off-by-one | bresenham  (ejemplos de los autores, ya incluidos en la imagen)
#                    inih        (escenario propio, en escenarios/inih de este repo)
#   <nombre-corrida> subcarpeta de corridas/ donde se guardan el log y los parches
#
# Guarda en /resultados/<nombre-corrida>/:
#   comando.txt   comando exacto de prophet
#   prophet.log   salida completa de prophet
#   resumen.txt   tiempo, codigo de salida y lineas finales del log
#   fixed-N       archivo fuente reparado (copiado de /tmp/fixed-N)
#   fixed-N.diff  diferencia contra el fuente original

set -u
if [ $# -lt 2 ]; then
    echo "uso: en-contenedor.sh <escenario> <nombre-corrida> [flags de prophet...]"
    exit 1
fi
ESC="$1"
NOMBRE="$2"
shift 2
EJ=/prophet-gpl/examples/engagement1

# 1) Arreglo de la imagen: generar libtest_runtime.so.
#    La linea del Dockerfile que la genera esta comentada. Sin ella no compila
#    ningun candidato con condicion abstracta ("Single building ... failed").
cd /prophet-gpl/src/.libs || exit 1
g++ -shared -fPIC /prophet-gpl/src/_test_runtime.cpp -o libtest_runtime.so || exit 1
ln -sf libtest_runtime.so libtest_runtime.so.0

# 2) Ubicar el escenario: los propios se copian desde /escenarios (montado en solo
#    lectura) a la carpeta de ejemplos, porque Prophet escribe en la carpeta del escenario.
if [ -d "/escenarios/$ESC" ]; then
    rm -rf "${EJ:?}/$ESC"
    cp -r "/escenarios/$ESC" "$EJ/$ESC"
elif [ ! -d "$EJ/$ESC" ]; then
    echo "No existe el escenario '$ESC' (ni en /escenarios ni en $EJ)"
    exit 2
fi
cd "$EJ/$ESC" || exit 1
rm -rf __tmp* /tmp/fixed-*   # restos de corridas anteriores

OUT="/resultados/$NOMBRE"
mkdir -p "$OUT"
echo "prophet run.conf $* -o $OUT" > "$OUT/comando.txt"

# 3) Ejecutar Prophet. -o es obligatorio en esta version (src/Main.cpp).
echo "Corriendo Prophet sobre '$ESC' (puede tardar varios minutos)..."
echo "  log: corridas/$NOMBRE/prophet.log"
INICIO=$(date +%s)
prophet run.conf "$@" -o "$OUT" > "$OUT/prophet.log" 2>&1
CODIGO=$?
FIN=$(date +%s)

# 4) Los parches quedan en /tmp/fixed-N (no en -o): copiarlos y generar el diff contra
#    el archivo fuente original que mas se le parece.
for f in /tmp/fixed-*; do
    [ -f "$f" ] || continue
    base=$(basename "$f")
    cp "$f" "$OUT/$base"
    mejor=""; menor=999999
    for s in $(find src -maxdepth 1 -type f \( -name '*.c' -o -name '*.cpp' \)); do
        n=$(diff "$s" "$f" | wc -l)
        if [ "$n" -lt "$menor" ]; then menor=$n; mejor=$s; fi
    done
    [ -n "$mejor" ] && diff "$mejor" "$f" > "$OUT/$base.diff"
    echo "$base: parche sobre $mejor"
done > "$OUT/parches.txt"

{
    echo "escenario: $ESC"
    echo "comando: $(cat "$OUT/comando.txt")"
    echo "tiempo: $((FIN - INICIO)) s"
    echo "codigo de salida: $CODIGO (0 = encontro parche, 1 = sin parche, 139 = crash de prophet)"
    cat "$OUT/parches.txt"
    grep -E "different repair candidate templates|first schema id|explored concrete|synthesis runs|Found a fix|ends|Total number of" "$OUT/prophet.log" | sort -u
} > "$OUT/resumen.txt"
rm -f "$OUT/parches.txt"

# Para que el usuario del host pueda borrar/modificar los archivos (el contenedor corre como root)
chmod -R a+rwX "$OUT"

cat "$OUT/resumen.txt"
for d in "$OUT"/fixed-*.diff; do
    [ -f "$d" ] || continue
    echo "===== $(basename "$d")"
    cat "$d"
done
exit $CODIGO
