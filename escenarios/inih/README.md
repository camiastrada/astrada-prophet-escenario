# Escenario Prophet: inih (bug real #197)

**Proyecto:** [inih](https://github.com/benhoyt/inih), parser de archivos `.ini` en C (~330 líneas en `ini.c`, licencia BSD).

**Bug:** con `INI_ALLOW_NO_VALUE=1`, las opciones sin valor (una línea con solo `name`) se ignoran si antes hubo un error de parseo. Por ejemplo, después de una sección sin cerrar como `[broken`.
- Código con bug: commit `57188e8` (padre del fix).
- Fix del desarrollador: commit `498f34b`, PR #197, julio de 2025. Está en `parche-desarrollador.diff`.
- Causa: `else if (!error) { ... }`. La condición `!error` saltea el handler después de un error. El fix la cambia por `else { ... }`.

**Programa de prueba (`src/prog.c`):** basado en `examples/ini_dump.c` de inih. Imprime cada llamada al handler y el código de error.

**Tests:**

| Test | Contenido | Tipo |
|---|---|---|
| 1 | `.ini` normal (secciones, `=`, `:`, comentario inline) | positivo |
| 2 | opciones sin valor, sin errores | positivo |
| 3 | sección sin cerrar seguida de una opción sin valor (test agregado por el fix upstream) | **negativo** |
| 4 | sección sin cerrar seguida de `clave = valor` | positivo |
| 5 | dos secciones sin cerrar (se reporta la primera línea con error) | positivo |

Los `.exp` se generaron con la versión arreglada. Con la versión con bug, solo falla el test 3.

**Reparación correcta esperada:** debilitar o eliminar la condición `!error`. En el espacio de Prophet corresponde a *condition loosening*: `else if (!error || C)`, con una condición `C` que sea verdadera en ese punto.

## Cómo correrlo

Desde la raíz del repositorio (ver el `README.md` principal):

```bash
# Sin el modelo (ranking de SPR): encuentra el parche en ~1,5 min
./scripts/correr.sh inih inih-sin-modelo -first-n-loc 200

# Con el modelo aprendido: a veces encuentra el mismo parche (~1,5 min) y a veces
# termina sin parche (~10 min), según la localización de errores
./scripts/correr.sh inih inih-modelo -first-n-loc 200 -feature-para /prophet-gpl/crawler/para-all.out
```

## Verificar el escenario sin Prophet

```bash
cp -r escenarios/inih/src /tmp/inih-check && make -C /tmp/inih-check
for i in 1 2 3 4 5; do
  /tmp/inih-check/prog escenarios/inih/tests/$i.in | diff -q - escenarios/inih/tests/$i.exp >/dev/null \
    && echo "test $i PASA" || echo "test $i FALLA"
done
```

Resultado esperado: falla solo el test 3.
