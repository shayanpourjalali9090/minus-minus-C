main: src/main.s
	as -Iinclude src/main.s -o bin/main.o && ld bin/main.o -o bin/main