# Makefile per a l'entorn Linux IA-32 (32 bits i386) dins de Docker
CC      = gcc
# Flags sense PIE per generar codi IA-32 net (com a les transparències d'ESC2 Tema 4)
CFLAGS_C   = -m32 -g -O0 -fno-pie -fno-pic -Wall
CFLAGS_DRV = -m32 -g -O2 -fno-pie -fno-pic -Wall
LDFLAGS    = -m32 -no-pie

TARGETS = draw_logic_c_gen.s benchmark

all: $(TARGETS)

# 1. Traducció IA-32 que fa el compilador de C (sense directives .cfi per llegir-lo millor)
draw_logic_c_gen.s: draw_logic.c draw_logic.h
	$(CC) -m32 -O0 -fno-pie -fno-pic -fno-asynchronous-unwind-tables -S draw_logic.c -o draw_logic_c_gen.s

# 2. Compilació de la rutina en C (sense optimitzar, tal com tradueix el compilador per defecte)
draw_logic_c.o: draw_logic.c draw_logic.h
	$(CC) $(CFLAGS_C) -c draw_logic.c -o draw_logic_c.o

# 3. Ensamblat de la nostra rutina optimitzada manualment en IA-32
draw_logic_asm.o: draw_logic_asm.s
	$(CC) -m32 -g -c draw_logic_asm.s -o draw_logic_asm.o

# 4. Compilació del programa de verificació i benchmark
benchmark.o: benchmark.c draw_logic.h
	$(CC) $(CFLAGS_DRV) -c benchmark.c -o benchmark.o

benchmark: benchmark.o draw_logic_c.o draw_logic_asm.o
	$(CC) $(LDFLAGS) -o benchmark benchmark.o draw_logic_c.o draw_logic_asm.o

# Desassemblat estil Tema 4 (objdump -d -M suffix)
disasm: draw_logic_c.o draw_logic_asm.o
	@echo "=== CODI OBJECTE GENERAT PEL COMPILADOR C (draw_logic_c.o) ==="
	objdump -d -M suffix draw_logic_c.o
	@echo ""
	@echo "=== CODI OBJECTE OPTIMITZAT EN ASM IA-32 (draw_logic_asm.o) ==="
	objdump -d -M suffix draw_logic_asm.o

run: all
	./benchmark

clean:
	rm -f *.o benchmark draw_logic_c_gen.s

.PHONY: all disasm run clean
