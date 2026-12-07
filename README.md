# Prophet: ejecución sobre escenarios

Material del punto 3 del TP de Reparación Automática de Software.
Paper: F. Long y M. Rinard, *Automatic Patch Generation by Learning Correct Code*, POPL 2016.

Permite ejecutar Prophet sobre tres escenarios: dos ejemplos de los autores (`off-by-one`, `bresenham`) y uno propio, armado a partir de un bug real de [inih](https://github.com/benhoyt/inih). La explicación completa está en el informe (`informe/prophet-escenarios-astrada.pdf`).

## Cómo correrlo

Requisitos: Docker y `make`.
- **Linux:** Docker instalado.
- **macOS:** Docker Desktop instalado y abierto, y `make` (viene con las herramientas de línea de comandos: `xcode-select --install`). La imagen es solo para x86 (`linux/amd64`). En Mac corre emulado (más lento)":

Desde esta carpeta:

```bash
make imagen     # 1. descarga la imagen de Prophet (~3 GB, una sola vez)
make todo       # 2. corre todos los escenarios (~5 a 15 min)
```

Cada corrida queda en `corridas/<escenario>/`. Los archivos importantes son:
- `resumen.txt`: tiempo, si encontró parche y estadísticas.
- `fixed-N.diff`: el parche generado por Prophet, como diferencia con el código original (el diff lo arma el script a partir de `fixed-N`).

Para comprobar que se replicó, se compara con `resultados/`, donde están nuestras corridas del informe. Los parches deberían ser idénticos (salvo `inih-modelo`, que a veces no encuentra parche).

Durante la corrida pueden aparecer mensajes `Segmentation fault` o `double free or corruption`. Son normales: vienen de parches candidatos que rompen el programa al ejecutar los tests, y Prophet los descarta.

## Correr un escenario solo

| Comando | Escenario | Flags | Tiempo aprox. | Resultado esperado |
|---|---|---|---|---|
| `make off-by-one` | off-by-one (C), autores | `-consider-all -first-n-loc 200` + modelo | < 1 min | 3 parches parcialmente instanciados |
| `make bresenham` | bresenham (C++), autores | `-cpp -consider-all -first-n-loc 200` + modelo | ~2 min | `int deltax` → `double deltax` |
| `make inih-sin-modelo` | inih (C), sin modelo | `-first-n-loc 200` | ~1,5 min | `else if (!error)` → `if ((!error) \|\| C)` |
| `make inih-modelo` | inih (C), con modelo | `-first-n-loc 200` + modelo | ~1,5 a 10 min | el mismo parche, **o ninguno** (ver abajo) |

"+ modelo" es `-feature-para /prophet-gpl/crawler/para-all.out`. `make limpiar` borra `corridas/` y `make` lista los comandos.

`inih-modelo` no da siempre el mismo resultado: de cuatro corridas, dos encontraron el parche (~1,5 min) y dos terminaron sin parche (~10 min, 4062 candidatos). Lo que cambia es la localización de errores, no los flags (ver el informe).

---

## Detalles 

### Qué hay en el repositorio

```
Makefile                   los comandos de arriba
escenarios/inih/           escenario propio (fuentes, tests, run.conf, revision.log, parche del desarrollador)
scripts/correr.sh          corre un escenario dentro de Docker (lo usa el Makefile)
scripts/en-contenedor.sh   pasos que se ejecutan dentro del contenedor (los llama correr.sh)
resultados/                logs y parches de las corridas del informe (ver resultados/README.md)
corridas/                  se crea al correr: resultados de las corridas nuevas
informe/                   informe (LaTeX y PDF)
```

### La imagen Docker

`rshariffdeen/prophet` incluye Prophet compilado (Ubuntu 16.04, LLVM/clang 3.6.1), el modelo aprendido (`/prophet-gpl/crawler/para-all.out`) y los ejemplos de los autores (`/prophet-gpl/examples/engagement1/`). Se arma a partir de https://github.com/rshariffdeen/prophet, una copia de la versión 0.1 publicada por los autores con modificaciones posteriores.

### Otros flags

`make -n <objetivo>` muestra el comando exacto que ejecuta cada objetivo. Para probar otros flags se puede usar el script directamente:

```bash
./scripts/correr.sh <escenario> <nombre-corrida> [flags de prophet]
# ejemplo:
./scripts/correr.sh inih mi-prueba -first-n-loc 200 -feature-para /prophet-gpl/crawler/para-all.out
```

Además de `resumen.txt` y los `fixed-N.diff`, cada corrida guarda `prophet.log` (salida completa), `comando.txt` (comando exacto) y `fixed-N` (el archivo fuente reparado completo).

### Problemas conocidos de la imagen

1. `-o` es obligatorio en esta versión.
2. Falta `libtest_runtime.so`. `scripts/en-contenedor.sh` la genera en cada corrida con `g++`.
3. Los parches se guardan en `/tmp/fixed-N` y no en la carpeta de `-o`.
4. La síntesis de condiciones no se ejecuta (`synthesis runs: 0`), por lo que los parches de condiciones quedan parcialmente instanciados (`__is_neg(...)`). Ver el informe.
