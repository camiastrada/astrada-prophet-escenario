/* Driver para el escenario de Prophet basado en inih (https://github.com/benhoyt/inih).
   Basado en examples/ini_dump.c del repo: parsea el .ini que recibe como
   argumento e imprime cada llamada al handler, y al final el codigo de error.
   Siempre termina con exit 0 para que simple-test.py compare solo la salida. */
#include <stdio.h>
#include "ini.h"

static int dumper(void* user, const char* section, const char* name,
                  const char* value)
{
    (void)user;
    if (value)
        printf("[%s] %s=%s\n", section, name, value);
    else
        printf("[%s] %s (sin valor)\n", section, name);
    return 1;
}

int main(int argc, char* argv[])
{
    int error;
    if (argc < 2) {
        printf("uso: prog archivo.ini\n");
        return 0;
    }
    error = ini_parse(argv[1], dumper, NULL);
    printf("error=%d\n", error);
    return 0;
}
