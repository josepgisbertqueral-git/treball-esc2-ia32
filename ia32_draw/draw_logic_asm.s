# ==============================================================================
# Fitxer: draw_logic_asm.s
# Arquitectura: IA-32 (Intel i386, 32 bits) - Sintaxi AT&T
# Convenció de crida: System V i386 (cdecl)
#
# Prototip en C:
#   int actualitzar_poma_asm(struct snakeSegment *snake, int len,
#                            int *pomaX, int *pomaY,
#                            const int *rand_coords);
#
# Disposició de la pila (després de pushl %ebp; movl %esp, %ebp):
#    8(%ebp) -> snake        (struct snakeSegment *, 8 bytes per element)
#   12(%ebp) -> len          (int)
#   16(%ebp) -> pomaX        (int *)
#   20(%ebp) -> pomaY        (int *)
#   24(%ebp) -> rand_coords  (const int *)
#
# Optimitzacions principals respecte al codi generat pel compilador:
#   1. Sortida ràpida (shrink-wrapping): si el cap no menja la poma (cas més
#      freqüent a cada fotograma), no es desa ni es restaura %ebx/%esi/%edi
#      ni es reserva espai a la pila.
#   2. Assignació completa en registres (0 accessos a la pila dins dels bucles):
#        %ebx = &snake[0]         (inici del vector)
#        %edx = &snake[nova_len]  (final del vector ampliat)
#        %eax = punter actual a rand_coords
#        %esi = candX             (coordenada X candidata en registre)
#        %edi = candY             (coordenada Y candidata en registre)
#        %ecx = punter mòbil &snake[i] dins del bucle de cerca
#   3. Aritmètica de punters (+8 bytes per iteració) en lloc de recalcular
#      base + i * 8 i llegir/escriure l'índex 'i' a la pila.
#   4. Reducció de cost aritmètic (strength reduction): multiplicació per
#      TILE (25 = 5 * 5) amb dues instruccions 'leal (%r,%r,4), %r' en lloc
#      d'usar el multiplicador 'imull'.
#   5. Eliminació de la variable booleana 'pomaValida' i d'escriptures
#      repetides a *pomaX/*pomaY: si es detecta col·lisió, es salta directe
#      a '.L_bucle_while'; només s'escriu a memòria un cop trobada la vàlida.
# ==============================================================================

    .text
    .globl actualitzar_poma_asm
    .type actualitzar_poma_asm, @function

actualitzar_poma_asm:
    pushl %ebp
    movl  %esp, %ebp

    # --- Camí ràpid: comprovem si el cap (snake[0]) toca la poma ---
    movl  12(%ebp), %eax            # %eax = len (valor de retorn si no menja)
    testl %eax, %eax                # si len <= 0, sortim immediatament
    jle   .L_ret_rapida

    movl  8(%ebp), %ecx             # %ecx = &snake[0]
    movl  16(%ebp), %edx            # %edx = punter pomaX
    movl  (%edx), %edx              # %edx = *pomaX
    cmpl  %edx, (%ecx)              # snake[0].x == *pomaX ?
    jne   .L_ret_rapida             # si X no coincideix, acabem sense tocar pila

    movl  20(%ebp), %edx            # %edx = punter pomaY
    movl  (%edx), %edx              # %edx = *pomaY
    cmpl  %edx, 4(%ecx)             # snake[0].y == *pomaY ?
    jne   .L_ret_rapida             # si Y no coincideix, acabem sense tocar pila

    # --- El cap ha menjat la poma: desem registres callee-saved ---
    pushl %ebx
    pushl %esi
    pushl %edi

    # --- Creixement de la serp: snake[len] = snake[len - 1]; len++ ---
    movl  %ecx, %ebx                # %ebx = &snake[0]
    leal  (%ebx, %eax, 8), %edx     # %edx = &snake[len] (8 bytes per segment)
    movl  -8(%edx), %esi            # %esi = snake[len - 1].x
    movl  -4(%edx), %edi            # %edi = snake[len - 1].y
    movl  %esi, (%edx)              # snake[len].x = snake[len - 1].x
    movl  %edi, 4(%edx)             # snake[len].y = snake[len - 1].y
    addl  $8, %edx                  # %edx = &snake[len + 1] (límit final del bucle)

    movl  24(%ebp), %eax            # %eax = punter rand_coords

.L_bucle_while:
    # --- Obtenim el següent parell aleatori (0..25) i avancem el punter ---
    movl  (%eax), %esi              # %esi = rand_x
    movl  4(%eax), %edi             # %edi = rand_y
    addl  $8, %eax                  # rand_coords += 2 (8 bytes)

    # --- candX = rand_x * 25 (25 = 5 * 5 usant leal) ---
    leal  (%esi, %esi, 4), %esi     # %esi = rand_x * 5
    leal  (%esi, %esi, 4), %esi     # %esi = rand_x * 25

    # --- candY = rand_y * 25 (25 = 5 * 5 usant leal) ---
    leal  (%edi, %edi, 4), %edi     # %edi = rand_y * 5
    leal  (%edi, %edi, 4), %edi     # %edi = rand_y * 25

    # --- Bucle intern: cerquem si (candX, candY) col·lideix amb la serp ---
    movl  %ebx, %ecx                # %ecx = &snake[0]

.L_bucle_for:
    cmpl  %esi, (%ecx)              # snake[i].x == candX ?
    jne   .L_seguent_segment        # si X és diferent, passem directe al següent
    cmpl  %edi, 4(%ecx)             # snake[i].y == candY ?
    je    .L_bucle_while            # COL·LISIÓ! Provem una nova posició aleatòria

.L_seguent_segment:
    addl  $8, %ecx                  # avancem punter al següent segment (+8 bytes)
    cmpl  %edx, %ecx                # %ecx < &snake[nova_len] ?
    jb    .L_bucle_for              # si queden segments, seguim cercant

    # --- Poma vàlida trobada! Escrivim *pomaX i *pomaY un sol cop a memòria ---
    movl  16(%ebp), %ecx            # %ecx = punter pomaX
    movl  %esi, (%ecx)              # *pomaX = candX
    movl  20(%ebp), %ecx            # %ecx = punter pomaY
    movl  %edi, (%ecx)              # *pomaY = candY

    # --- Retornem nova_len = (&snake[nova_len] - &snake[0]) / 8 a %eax ---
    movl  %edx, %eax
    subl  %ebx, %eax
    shrl  $3, %eax

    popl  %edi
    popl  %esi
    popl  %ebx

.L_ret_rapida:
    popl  %ebp
    ret

    .size actualitzar_poma_asm, .-actualitzar_poma_asm
    .section .note.GNU-stack,"",@progbits
