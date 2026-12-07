CFLAGS=-std=c99 -DINI_ALLOW_NO_VALUE=1

prog: prog.o ini.o
	gcc -o prog prog.o ini.o

prog.o: prog.c ini.h
ini.o: ini.c ini.h
