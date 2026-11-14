#include <stdio.h>
#include <stdlib.h>
#include <string.h>
#include <math.h>
#include <sys/time.h>
#include <omp.h>

int mysolutions = 0;
#pragma omp threadprivate(mysolutions)

// comprobar si la reina en la columna 'j' entra en conflicto con las anteriores
int ok(int j, int *state) {
    for (int i = 0; i < j; i++) {
        // comprobar si comparten fila o diagonal
        if (state[i] == state[j] || abs(state[i] - state[j]) == (j - i)) {
            return 0; // conflicto
        }
    }
    return 1; 
}

void nqueens_seq(int n, int j, int *state) {
    if (n == j) {
        mysolutions++;
        return;
    }
    
    // probar cada fila 'i' para la columna actual 'j'
    for (int i = 0; i < n; i++) {
        state[j] = i;
        if (ok(j, state)) {
            nqueens_seq(n, j + 1, state);
        }
    }
}

void nqueens_omp(int n, int j, int *state, int cutoff) {
    if (j >= cutoff) {
        nqueens_seq(n, j, state);
        return;
    }

    for (int i = 0; i < n; i++) {
        #pragma omp task
        {
            int *new_state = (int *)malloc(n * sizeof(int));
            memcpy(new_state, state, n * sizeof(int));
            new_state[j] = i;

            if (ok(j, new_state)) {
                nqueens_omp(n, j + 1, new_state, cutoff);
            }
            free(new_state);
        }
    }
    #pragma omp taskwait
}

int main(int argc, char *argv[]) {
    if (argc != 4) {
        printf("Uso: %s <numero_reinas> <num_hilos> <cutoff>\n", argv[0]);
        return 1;
    }

    int n = atoi(argv[1]);
    int num_hilos = atoi(argv[2]);
    int cutoff = atoi(argv[3]);
    int solutions = 0;
    struct timeval inicio, fin;

    omp_set_num_threads(num_hilos);

    // tiempo
    gettimeofday(&inicio, NULL);
    
    #pragma omp parallel
    {
        mysolutions = 0;

        #pragma omp single
        {
            int *state = (int *)malloc(n * sizeof(int));
            nqueens_omp(n, 0, state, cutoff);
            free(state);
        }

        #pragma omp atomic
        solutions += mysolutions;
    }
    
    gettimeofday(&fin, NULL);
    double tiempo = (fin.tv_sec - inicio.tv_sec) + (fin.tv_usec - inicio.tv_usec) / 1000000.0;

    printf("Soluciones para %d Reinas: %d\n", n, solutions);
    printf("Tiempo paralelo (%d hilos, cutoff %d): %f segundos\n", num_hilos, cutoff, tiempo);

    return 0;
}