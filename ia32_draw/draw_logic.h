#ifndef DRAW_LOGIC_H
#define DRAW_LOGIC_H

#ifdef __cplusplus
extern "C" {
#endif

#define TILE 25
#define GRID_MAX 26 /* Valors de dist(0, 25): 0..25 -> 26 caselles per eix */

/*
 * Mateixa estructura que a activitat-simple-engine/script.cpp
 * En IA-32 ocupa 8 bytes contigus a memòria:
 *   offset +0: int x (4 bytes)
 *   offset +4: int y (4 bytes)
 */
struct snakeSegment {
    int x;
    int y;
};

/*
 * Versió en C de la lògica de la serp dins de draw() (script.cpp, línies 96-115,
 * amb el bug final de les línies 116-117 corregit).
 *
 * Paràmetres:
 *   snake       - Punter al vector de segments de la serp (capacitat >= len + 1)
 *   len         - Nombre actual de segments de la serp (len >= 1)
 *   pomaX       - Punter a la coordenada X actual de la poma (en píxels)
 *   pomaY       - Punter a la coordenada Y actual de la poma (en píxels)
 *   rand_coords - Punter a una seqüència d'enters aleatoris entre 0 i 25
 *
 * Retorna:
 *   La nova longitud de la serp (len + 1 si ha menjat la poma, o len si no).
 */
int actualitzar_poma_c(struct snakeSegment *snake, int len,
                       int *pomaX, int *pomaY,
                       const int *rand_coords);

/*
 * Versió equivalent optimitzada manualment en assemblador IA-32 (sintaxi AT&T).
 */
int actualitzar_poma_asm(struct snakeSegment *snake, int len,
                         int *pomaX, int *pomaY,
                         const int *rand_coords);

#ifdef __cplusplus
}
#endif

#endif /* DRAW_LOGIC_H */
