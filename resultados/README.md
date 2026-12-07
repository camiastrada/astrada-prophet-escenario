# Resultados de las corridas del informe

Copias de las corridas hechas para el informe (imagen `rshariffdeen/prophet`, con el arreglo de `libtest_runtime.so` salvo donde se indica). Las corridas nuevas que se hagan con `scripts/correr.sh` quedan en `corridas/`, no acá.

En cada carpeta:
- `prophet.log`: salida completa de Prophet.
- `fixed-N`: archivo fuente reparado que generó Prophet (originalmente en `/tmp/fixed-N` dentro del contenedor).
- `fixed-N.diff`: diferencia entre el fuente original y `fixed-N`.

| Carpeta | Escenario | Flags de Prophet | Resultado |
|---|---|---|---|
| `off-by-one/` | autores, C | `-consider-all -first-n-loc 200 -feature-para para-all.out` | 3 parches parcialmente instanciados (`__is_neg`). 334 candidatos, 13 compilaciones, 127 evaluaciones |
| `off-by-one/prophet-sin-libtest.log` | autores, C | ídem, **sin** el arreglo de `libtest_runtime.so` | sin parche: no compila ningún candidato con condición abstracta. 151 compilaciones |
| `bresenham/` | autores, C++ | `-cpp -consider-all -first-n-loc 200 -feature-para para-all.out` | 2 parches concretos y correctos (`int deltax` → `double deltax`; `int deltay` → `double deltay`). 2381 candidatos, 210 compilaciones, 218 evaluaciones |
| `inih-modelo/` | propio, C | `-first-n-loc 200 -feature-para para-all.out` | parche correcto (parcialmente instanciado), 1º válido en la posición 53. 989 explorados, 61 compilaciones, 512 evaluaciones, 1 min 31 s. `prophet-repeticion.log`: segunda corrida, mismo resultado |
| `inih-modelo-sin-parche/` | propio, C | `-consider-all -first-n-loc 200 -feature-para para-all.out` | sin parche. 4062 candidatos explorados, 484 compilaciones, 2937 evaluaciones, 8 min 29 s. En inih `-consider-all` no tiene efecto (el `run.conf` no define `bugged_file`), así que es la misma configuración que `inih-modelo/`: la diferencia viene de la localización de errores (ver abajo) |
| `inih-sin-modelo/` | propio, C | `-first-n-loc 200` | mismo parche, 1º válido en la posición 10. 1178 explorados, 41 compilaciones, 530 evaluaciones, 1 min 23 s |

Sobre `inih-modelo`: la misma configuración dio resultados distintos en distintas corridas (dos veces parche con 7865 candidatos, dos veces sin parche con 4062). Las dos empiezan igual, pero la localización de errores devuelve ubicaciones distintas (la primera ubicación es `ini.c:280` en un caso e `ini.c:204` en el otro).

`para-all.out` = `/prophet-gpl/crawler/para-all.out` (modelo aprendido incluido en la imagen).

Líneas útiles para buscar en los logs:
- `Total N different repair candidate templates`: tamaño del espacio generado.
- `The first schema id that generates patch: N`: posición en el ranking del primer candidato que pasó todos los tests.
- `The total number of synthesis runs: 0`: la síntesis de condiciones no se ejecutó (ver informe).
- `Found a fix! Store to: /tmp/fixed-N` y `Repair process ends ...`: resultado.
- Bloques `Preprocess the following candidate with <Tester>` / `Priority` / `At location`: cada candidato, con su puntaje y ubicación.
