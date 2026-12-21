# Projecte ESC2 — Traducció i Optimització IA-32 de `draw()` (Snake)

Aquesta carpeta conté tot l'entorn Docker Linux IA-32 (32 bits `i386`), el codi C aïllat de la lògica de `draw()` de `activitat-simple-engine/script.cpp`, la traducció a assemblador generada pel compilador, la nostra rutina optimitzada manualment en ASM IA-32 i el banc de proves i *benchmark*.

## Estructura de fitxers

- `Dockerfile` / `entrar_docker.sh`: Contenidor Linux IA-32 (`debian:bookworm-slim` per a `linux/386`) amb `gcc`, `gdb`, `objdump` i `make`.
- `draw_logic.h` / `draw_logic.c`: Lògica algorísmica de la serp extreta de `draw()` (`script.cpp`, línies 96–115, amb el *bug* de les línies 116–117 corregit).
- `draw_logic_c_gen.s`: Codi assemblador IA-32 generat pel compilador (`gcc -m32 -O0 -S`) per estudiar com tradueix el codi C.
- `draw_logic_asm.s`: Versió optimitzada manualment en assemblador IA-32 (sintaxi AT&T, convenció `cdecl`).
- `benchmark.c`: Verificació funcional (1.002 escenaris) i comparativa de temps d'execució C vs. ASM IA-32.
- `Makefile`: Regles automatitzades per compilar, generar `.s`, desassemblar amb `objdump` i executar el *benchmark*.

## Ús ràpid des del Mac

### 1. Entrar a una terminal interactiva IA-32 dins de Docker
```bash
cd ia32_draw
./entrar_docker.sh
```

Un cop dins del contenidor (`/workspace/ia32_draw`):
```bash
make clean all   # Genera draw_logic_c_gen.s i compila l'executable de 32 bits
make disasm      # Mostra el codi màquina amb objdump -d -M suffix (C vs ASM)
make run         # Executa els tests de verificació i el benchmark de rendiment
```

### 2. Inspeccionar amb `gdb` (com a les transparències del Tema 4)
Dins del contenidor:
```bash
gdb ./benchmark
(gdb) disassemble actualitzar_poma_c
(gdb) disassemble actualitzar_poma_asm
(gdb) quit
```
