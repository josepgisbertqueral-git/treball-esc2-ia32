#include "draw_logic.h"

/*
 * Traducció directa a C pur de la lògica algorísmica de draw() a script.cpp:
 *   - Comprova si el cap de la serp (snake[0]) coincideix amb la poma (*pomaX, *pomaY).
 *   - Si menja la poma:
 *       1. Duplica l'últim segment al final del vector (snake.push_back(snake.back())).
 *       2. Genera noves coordenades aleatòries multiplicades per TILE (25) i recorre
 *          tot el vector de la serp per garantir que la nova poma no aparegui a sobre
 *          de cap segment del cos.
 */
int actualitzar_poma_c(struct snakeSegment *snake, int len,
                       int *pomaX, int *pomaY,
                       const int *rand_coords)
{
    if (len <= 0) {
        return len;
    }

    if (snake[0].x == *pomaX && snake[0].y == *pomaY) {
        /* Creixement de la serp: snake.push_back(snake.back()) */
        snake[len] = snake[len - 1];
        len++;

        int pomaValida = 0;
        int idx_rand = 0;

        /* Evitem que la poma apareixi a sobre de la serp */
        while (!pomaValida) {
            pomaValida = 1;
            *pomaX = rand_coords[idx_rand] * TILE;
            *pomaY = rand_coords[idx_rand + 1] * TILE;
            idx_rand += 2;

            for (int i = 0; i < len; i++) {
                if (snake[i].x == *pomaX && snake[i].y == *pomaY) {
                    pomaValida = 0;
                    break;
                }
            }
        }
    }

    return len;
}
