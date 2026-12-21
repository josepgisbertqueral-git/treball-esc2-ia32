# Guia Tècnica: Anàlisi i Optimització en IA-32 de `draw()` (Snake)

Aquest document explica tot el procés seguit al projecte d'**ESC2** perquè totes les integrants de l'equip puguin entendre i defensar cada part del codi.

---

## 1. Del Codi Original (`script.cpp` en C++) a C Pur (`draw_logic.c`)

A [`activitat-simple-engine/script.cpp`](../activitat-simple-engine/script.cpp), la funció `draw()` (línies 88–119) fa dues coses:
1. **Dibuix amb SFML/OpenGL** (línies 89–95): crides a `simpleEngine.drawRectangle(...)`. Depenen de la targeta gràfica i no s'acceleren passant el bucle a ASM.
2. **Lògica algorísmica sobre vectors** (línies 96–118): comprovar si el cap (`snake[0]`) menja la poma, ampliar el vector copiant l'últim segment i cercar amb `while` + `for` una nova posició aleatòria (`* 25`) que no col·lideixi amb cap segment de la serp.

### Adaptacions fetes per passar-ho a C pur ([`draw_logic.c`](../ia32_draw/draw_logic.c))
- **De `std::vector<snakeSegment>` a punter contigu:** `std::vector` emmagatzema els elements seguits a RAM. Passem `struct snakeSegment *snake` (8 bytes per element: `int x` a `+0` i `int y` a `+4`) i `int len`, evitant les milers de línies d'assemblador de plantilles STL de C++.
- **De `mt19937` a `const int *rand_coords`:** garanteix un *benchmark* just i 100% reproduïble on C i ASM processen exactament les mateixes tirades (`0..25`).
- **`extern "C"` a [`draw_logic.h`](../ia32_draw/draw_logic.h):** desactiva el *name mangling* de C++ perquè l'enllaçador (*linker*) pugui unir C++, C i ASM sota convenció `cdecl`.
- **Correcció d'un *bug* original:** a `script.cpp` (línies 116–117), just després del `while (!pomaValida)` es tornaven a sobreescriure `pomaX` i `pomaY` a l'atzar sense validar.

---

## 2. Com Tradueix el Compilador el Codi C a IA-32 ([`draw_logic_c_gen.s`](../ia32_draw/draw_logic_c_gen.s))

Compilant amb `gcc -m32 -O0 -S`, el compilador genera **87 instruccions (313 bytes)** i organitza el marc de pila (`%ebp`) així:

| Adreça a la Pila | Contingut | Descripció |
| :--- | :--- | :--- |
| `24(%ebp)` | `rand_coords` | 5è paràmetre (`const int *`) |
| `20(%ebp)` | `pomaY` | 4t paràmetre (`int *`) |
| `16(%ebp)` | `pomaX` | 3r paràmetre (`int *`) |
| `12(%ebp)` | `len` | 2n paràmetre (`int`) |
| `8(%ebp)` | `snake` | 1r paràmetre (`struct snakeSegment *`) |
| `-4(%ebp)` | `pomaValida` | Variable local a RAM |
| `-8(%ebp)` | `idx_rand` | Variable local a RAM |
| `-12(%ebp)` | `i` | Comptador del `for` a RAM |

### Els 4 colls d'ampolla detectats a `draw_logic_c_gen.s`
1. **Abús de la pila (RAM) i registres desaprofitats:** `i`, `idx_rand` i `pomaValida` es llegeixen i s'escriuen a memòria contínuament (a la línia 95 fa `addl $1, -12(%ebp)` i a la línia 97 torna a fer `movl -12(%ebp), %eax`!), mentre `%ebx`, `%esi` i `%edi` no s'utilitzen.
2. **Recàlcul constant d'adreces dels vectors:** dins del bucle `.L8` calcula `snake + i * 8` per llegir `snake[i].x`; si coincideix, esborra el registre i **torna a calcular `snake + i * 8` des de zero** per llegir `snake[i].y`.
3. **Escriptura i lectura prematura de `*pomaX` i `*pomaY`:** escriu cada candidat a memòria abans de saber si és vàlid, i dins del `for` fa dues lectures de RAM (`16(%ebp)` $\rightarrow$ `(%eax)`) a cada segment.
4. **Multiplicació `* 25` llarga (5 instruccions) i bandera `pomaValida` redundant:** en xocar escriu un `0` a `-4(%ebp)`, salta a `.L5` i immediatament torna a llegir `-4(%ebp)` per comprovar si és `0`.

---

## 3. Les 5 Optimitzacions Manuals a [`draw_logic_asm.s`](../ia32_draw/draw_logic_asm.s)

La nostra rutina redueix el codi a **42 instruccions (117 bytes, -62,6%)**:

1. **Sortida ràpida (*Shrink-wrapping*):** si `snake[0]` no coincideix amb la poma (cas habitual en el 95% dels fotogrames), surt usant només registres volàtils (`%eax`, `%ecx`, `%edx`) sense fer `pushl` de `%ebx`, `%esi` ni `%edi`.
2. **100% de l'estat en els 6 registres d'IA-32 (0 variables a la pila):**
   - `%ebx` = `&snake[0]` (inici del vector)
   - `%edx` = `&snake[nova_len]` (final del vector ampliat)
   - `%ecx` = punter mòbil `&snake[i]`
   - `%eax` = punter mòbil a `rand_coords`
   - `%esi`, `%edi` = candidats `candX` i `candY` (només s'escriuen a `*pomaX` i `*pomaY` **un únic cop al final**!)
3. **Aritmètica de punters (`+8` bytes) en lloc d'índexs:** avancem `%ecx` amb `addl $8, %ecx` i `%eax` amb `addl $8, %eax`, eliminant els comptadors `i` i `idx_rand` i les multiplicacions d'índex.
4. **Multiplicació per `25` en 2 cicles amb `leal` (*Strength Reduction*):** com que $25 = 5 \times 5$, encadenem dues instruccions `leal (%esi, %esi, 4), %esi` sobre el mateix registre sense usar `imull`.
5. **Eliminació del flag `pomaValida`:** si `cmpl %edi, 4(%ecx)` detecta col·lisió, `je .L_bucle_while` salta directament a provar el següent candidat. El bucle intern passa de **13–21 instruccions i 9 accessos RAM** a **només 5 instruccions i 1 sola lectura RAM** en el 96% dels segments!
