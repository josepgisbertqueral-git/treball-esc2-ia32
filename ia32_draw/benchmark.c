#define _POSIX_C_SOURCE 199309L
#include <stdio.h>
#include <stdlib.h>
#include <string.h>
#include <time.h>
#include "draw_logic.h"

#define MAX_SNAKE 700
#define RAND_POOL_SIZE 4096

static double dif_ms(struct timespec t0, struct timespec t1)
{
    return (double)(t1.tv_sec - t0.tv_sec) * 1000.0 +
           (double)(t1.tv_nsec - t0.tv_nsec) / 1000000.0;
}

/* Construeix una serp de longitud 'len' col·locada en caselles úniques del tauler 26x26 */
static void construir_serp(struct snakeSegment *snake, int len)
{
    for (int i = 0; i < len; i++) {
        int gx = i % GRID_MAX;
        int gy = i / GRID_MAX;
        snake[i].x = gx * TILE;
        snake[i].y = gy * TILE;
    }
}

/* Verifica que C i ASM produeixen exactament el mateix resultat en múltiples casos */
static int executar_tests_verificacio(void)
{
    printf("=== 1. VERIFICACIO FUNCIONAL (C vs ASM IA-32) ===\n");

    struct snakeSegment s_c[MAX_SNAKE];
    struct snakeSegment s_asm[MAX_SNAKE];
    int rand_seq[RAND_POOL_SIZE];

    /* Cas A: El cap NO toca la poma */
    construir_serp(s_c, 5);
    memcpy(s_asm, s_c, sizeof(s_c));
    int px_c = 500, py_c = 500;
    int px_a = 500, py_a = 500;
    rand_seq[0] = 10; rand_seq[1] = 10;

    int len_c = actualitzar_poma_c(s_c, 5, &px_c, &py_c, rand_seq);
    int len_a = actualitzar_poma_asm(s_asm, 5, &px_a, &py_a, rand_seq);
    if (len_c != 5 || len_a != 5 || px_c != px_a || py_c != py_a) {
        printf("[ERROR] Fallada al Cas A (sense menjar poma)\n");
        return 0;
    }
    printf("  [OK] Cas A: Cap no menja poma (sortida rapida).\n");

    /* Cas B: El cap menja la poma i hi ha diverses col·lisions amb el cos i la cua nova */
    construir_serp(s_c, 10); /* Ocupa (0,0), (25,0), ..., (225,0) */
    memcpy(s_asm, s_c, sizeof(s_c));
    px_c = s_c[0].x; py_c = s_c[0].y;
    px_a = s_asm[0].x; py_a = s_asm[0].y;

    /* Primeres 3 proves col·lideixen amb segments 0, 5 i 9; la 4a (15, 12) és lliure */
    int seq_col[] = { 0, 0,   5, 0,   9, 0,   15, 12 };
    len_c = actualitzar_poma_c(s_c, 10, &px_c, &py_c, seq_col);
    len_a = actualitzar_poma_asm(s_asm, 10, &px_a, &py_a, seq_col);

    if (len_c != 11 || len_a != 11 || px_c != 15 * TILE || px_a != px_c ||
        py_c != 12 * TILE || py_a != py_c ||
        memcmp(s_c, s_asm, (size_t)len_c * sizeof(struct snakeSegment)) != 0) {
        printf("[ERROR] Fallada al Cas B (col·lisions multiples)\n");
        return 0;
    }
    printf("  [OK] Cas B: Creixement + descart de col·lisions amb el cos (%d,%d).\n", px_a, py_a);

    /* Cas C: 1.000 escenaris aleatoris amb serps de fins a 550 segments */
    srand(42);
    for (int t = 0; t < 1000; t++) {
        int len = 1 + (rand() % 550);
        construir_serp(s_c, len);
        memcpy(s_asm, s_c, (size_t)(len + 2) * sizeof(struct snakeSegment));

        /* Assegurem que al final del buffer sempre hi hagi una casella garantida lliure (25,25) */
        for (int r = 0; r < RAND_POOL_SIZE - 2; r++) {
            rand_seq[r] = rand() % GRID_MAX;
        }
        rand_seq[RAND_POOL_SIZE - 2] = 25;
        rand_seq[RAND_POOL_SIZE - 1] = 25;

        int menja = (t % 4 != 0); /* 75% dels tests mengen poma, 25% no */
        px_c = menja ? s_c[0].x : 625;
        py_c = menja ? s_c[0].y : 625;
        px_a = px_c;
        py_a = py_c;

        len_c = actualitzar_poma_c(s_c, len, &px_c, &py_c, rand_seq);
        len_a = actualitzar_poma_asm(s_asm, len, &px_a, &py_a, rand_seq);

        if (len_c != len_a || px_c != px_a || py_c != py_a ||
            memcmp(s_c, s_asm, (size_t)len_c * sizeof(struct snakeSegment)) != 0) {
            printf("[ERROR] Discrepancia al test aleatori #%d (len=%d)\n", t, len);
            return 0;
        }
    }
    printf("  [OK] Cas C: 1.000 escenaris aleatoris (fins a 550 segments) 100%% identics!\n\n");
    return 1;
}

/* Mesura el temps de C vs ASM per a una longitud de serp donada */
static void benchmark_longitud(int snake_len, int iteracions)
{
    struct snakeSegment serp[MAX_SNAKE];
    int rand_pool[RAND_POOL_SIZE];

    srand(12345 + (unsigned int)snake_len);
    for (int i = 0; i < RAND_POOL_SIZE - 2; i++) {
        rand_pool[i] = rand() % GRID_MAX;
    }
    /* Garantim casella lliure de seguretat al final (25, 25 -> index 675 > MAX_SNAKE) */
    rand_pool[RAND_POOL_SIZE - 2] = 25;
    rand_pool[RAND_POOL_SIZE - 1] = 25;

    construir_serp(serp, snake_len);
    int capX = serp[0].x;
    int capY = serp[0].y;

    struct timespec t0, t1;
    volatile int acum_c = 0;
    volatile int acum_asm = 0;

    /* --- Mesura C --- */
    clock_gettime(CLOCK_MONOTONIC, &t0);
    for (int it = 0; it < iteracions; it++) {
        int px = capX;
        int py = capY;
        int offset = (it * 2) & 2047;
        int nlen = actualitzar_poma_c(serp, snake_len, &px, &py, &rand_pool[offset]);
        acum_c += px + py + nlen;
    }
    clock_gettime(CLOCK_MONOTONIC, &t1);
    double ms_c = dif_ms(t0, t1);

    /* --- Mesura ASM IA-32 --- */
    construir_serp(serp, snake_len);
    clock_gettime(CLOCK_MONOTONIC, &t0);
    for (int it = 0; it < iteracions; it++) {
        int px = capX;
        int py = capY;
        int offset = (it * 2) & 2047;
        int nlen = actualitzar_poma_asm(serp, snake_len, &px, &py, &rand_pool[offset]);
        acum_asm += px + py + nlen;
    }
    clock_gettime(CLOCK_MONOTONIC, &t1);
    double ms_asm = dif_ms(t0, t1);

    if (acum_c != acum_asm) {
        printf("[ERROR] Checksum diferent durant el benchmark!\n");
        exit(1);
    }

    double speedup = (ms_asm > 0.0) ? (ms_c / ms_asm) : 0.0;
    double estalvi = (ms_c > 0.0) ? ((ms_c - ms_asm) / ms_c * 100.0) : 0.0;

    printf("  %-14d | %-12d | %10.2f ms | %10.2f ms |   %5.2fx  |  -%5.1f%%\n",
           snake_len, iteracions, ms_c, ms_asm, speedup, estalvi);
}

int main(void)
{
    printf("==========================================================================\n");
    printf("  PROJECTE ESC2 - ANALISI I OPTIMITZACIO IA-32 DE LA FUNCIO draw() (SERP)\n");
    printf("  Arquitectura punter: %zu bits (sizeof(void*) = %zu bytes)\n",
           sizeof(void *) * 8, sizeof(void *));
    printf("==========================================================================\n\n");

    if (!executar_tests_verificacio()) {
        return 1;
    }

    printf("=== 2. BENCHMARK DE RENDIMENT: CODI C (-O0) vs ASM IA-32 OPTIMITZAT ===\n");
    printf("  Segments serp  | Iteracions   |   Temps C     |  Temps ASM    |  Speedup  |  Estalvi\n");
    printf("  ---------------+--------------+---------------+---------------+-----------+----------\n");

    benchmark_longitud(25,  500000);
    benchmark_longitud(200, 250000);
    benchmark_longitud(450, 150000);

    printf("\n");
    return 0;
}
