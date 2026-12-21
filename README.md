# Projecte ESC2 — Traducció i Optimització en IA-32 (`draw()` · Joc de la Serp)

Repositori de treball en equip d'**Estructura de Computadors 2 (UPC EPSEVG — Tema 4: Repte ASM IA-32)**.

En aquest projecte analitzem com el compilador tradueix a assemblador **IA-32 (Intel 32 bits, sintaxi AT&T)** la lògica algorísmica sobre vectors de la funció `draw()` del joc de la serp (`activitat-simple-engine`), identifiquem els seus colls d'ampolla i implementem una versió optimitzada manualment en assemblador IA-32 que redueix el temps d'execució fins a un **65,2% (2,88x més ràpid)**.

---

## Estructura del Repositori

- **[`ia32_draw/`](ia32_draw/)** — **Nucli del projecte IA-32 i entorn Docker (`linux/386`):**
  - [`draw_logic.h`](ia32_draw/draw_logic.h) / [`draw_logic.c`](ia32_draw/draw_logic.c): Lògica algorísmica de la serp aïllada en C pur a partir de `draw()` (amb el *bug* de les línies 116–117 corregit).
  - [`draw_logic_c_gen.s`](ia32_draw/draw_logic_c_gen.s): Codi assemblador IA-32 generat automàticament pel compilador (`gcc -m32 -O0 -S`).
  - [`draw_logic_asm.s`](ia32_draw/draw_logic_asm.s): Rutina optimitzada manualment en assemblador IA-32 (registres, punters `+8` bytes, `leal` per `* 25`, *shrink-wrapping* i eliminació de `pomaValida`).
  - [`benchmark.c`](ia32_draw/benchmark.c): Banc de proves (1.002 tests funcionals) i comparativa de rendiment C vs. ASM IA-32.
  - [`Dockerfile`](ia32_draw/Dockerfile), [`entrar_docker.sh`](ia32_draw/entrar_docker.sh) i [`Makefile`](ia32_draw/Makefile): Entorn Linux IA-32 llest per a Mac (Apple Silicon / Intel), Linux o Windows (WSL).
- **[`docs/GUIA_PROJECTE_IA32.md`](docs/GUIA_PROJECTE_IA32.md)** — Explicació tècnica completa pas a pas (marc de pila `%ebp`, colls d'ampolla del compilador i les 5 optimitzacions manuals).
- **[`Presentacio_ESC2_IA32.html`](Presentacio_ESC2_IA32.html)** — Presentació de 9 diapositives amb guió oral integrat (obrir al navegador; es pot exportar directament a PDF horitzontal amb `Cmd+P` / `Ctrl+P`).
- **[`activitat-simple-engine/`](activitat-simple-engine/)** — Codi original en C++/SFML del joc de la serp ([`script.cpp`](activitat-simple-engine/script.cpp)).
- **Material de referència de l'assignatura:** `ESC2Tema4_2026 - ESC2Tema4_2026.pdf`, `Rutines en C_idees.pdf` i `Recursos ASM IA32-20261221.zip`.

---

## Com executar el projecte (Mac, Linux o Windows amb Docker)

1. Assegura't de tenir **Docker Desktop** obert.
2. Obre una terminal a la carpeta del projecte i executa:

```bash
cd ia32_draw
./entrar_docker.sh
```

3. Un cop dins de la consola Linux de 32 bits (`/workspace/ia32_draw`):

```bash
make clean all   # Genera draw_logic_c_gen.s i compila l'executable elf32-i386
make run         # Executa els 1.002 tests funcionals i el benchmark C vs ASM
make disasm      # Compara el codi màquina amb objdump -d -M suffix
```

També pots inspeccionar qualsevol de les dues funcions amb `gdb`:

```bash
gdb ./benchmark
(gdb) disassemble actualitzar_poma_c
(gdb) disassemble actualitzar_poma_asm
(gdb) quit
```

---

## Resum de Resultats

| Longitud vector serp | Iteracions | Temps IA-32 Compilador C | Temps Nostre ASM IA-32 | *Speedup* | Temps estalviat |
| :---: | :---: | :---: | :---: | :---: | :---: |
| **25 segments** | 500.000 | 85,12 ms | **43,80 ms** | **1,94x** | **-48,5%** |
| **200 segments** | 250.000 | 285,58 ms | **109,83 ms** | **2,60x** | **-61,5%** |
| **450 segments** | 150.000 | 643,36 ms | **223,75 ms** | **2,88x** | **-65,2%** |
