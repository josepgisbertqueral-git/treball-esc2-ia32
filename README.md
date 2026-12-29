# IA-32 Assembly Optimization (`draw()` — Snake Game Loop)

Low-level translation and manual optimization of the Snake game `draw()` vector logic from C++/SFML into **IA-32 x86 assembly (32-bit, AT&T syntax, `cdecl`)**, developed for Computer Structure 2 (ESC2) at UPC (EPSEVG).

By eliminating stack locals, keeping working pointers and coordinates in CPU registers, applying pointer arithmetic (`+8` bytes per segment), using `leal` for `* 25` scaling, and shrink-wrapping callee-saved registers, the hand-written assembly routine reduces execution time by up to **65.2% (2.88x speedup)** compared to GCC `-O0` output.

## Repository Structure

- [`ia32_draw/`](ia32_draw/) — Isolated C/IA-32 core, benchmark suite, and reproducible `linux/386` Docker environment:
  - `draw_logic.h` / `draw_logic.c`: Pure C extraction of the snake collision and apple-spawning logic from `activitat-simple-engine/script.cpp`.
  - `draw_logic_c_gen.s` / `draw_logic_c_gen_comentat.s`: Compiler-generated IA-32 assembly (`gcc -m32 -O0 -S`) and annotated analysis.
  - `draw_logic_asm.s`: Hand-optimized IA-32 assembly implementation (`actualitzar_poma_asm`).
  - `benchmark.c`: 1,002 functional verification tests and C vs. IA-32 assembly performance benchmark.
  - `Dockerfile`, `entrar_docker.sh`, `Makefile`: Self-contained 32-bit Linux build and debugging environment (`gcc`, `gdb`, `objdump`, `make`).
- [`activitat-simple-engine/`](activitat-simple-engine/) — Original C++/SFML Snake application (`script.cpp`).

## Running with Docker

Requires Docker Desktop (works on macOS Apple Silicon/Intel, Linux, and Windows WSL):

```bash
cd ia32_draw
./entrar_docker.sh
```

Inside the 32-bit Linux container (`/workspace/ia32_draw`):

```bash
make clean all   # Generates draw_logic_c_gen.s and builds the elf32-i386 binary
make run         # Runs 1,002 functional tests and the C vs. ASM benchmark
make disasm      # Compares generated object code via objdump -d -M suffix
```

Inspect functions interactively with `gdb`:

```bash
gdb ./benchmark
(gdb) disassemble actualitzar_poma_c
(gdb) disassemble actualitzar_poma_asm
(gdb) quit
```

## Benchmark Results

| Snake Length | Iterations | GCC `-O0` IA-32 (C) | Hand-Optimized IA-32 (ASM) | Speedup | Time Saved |
| :---: | :---: | :---: | :---: | :---: | :---: |
| 25 segments | 500,000 | 85.12 ms | 43.80 ms | 1.94x | -48.5% |
| 200 segments | 250,000 | 285.58 ms | 109.83 ms | 2.60x | -61.5% |
| 450 segments | 150,000 | 643.36 ms | 223.75 ms | 2.88x | -65.2% |
