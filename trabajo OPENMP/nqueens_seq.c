#include <stdio.h>
#include <stdlib.h>
#include <math.h>
#include <sys/time.h>

// Función para comprobar si la reina en la columna 'j' entra en conflicto con las anteriores
int ok(int j, int *state) {
    for (int i = 0; i < j; i++) {
        // Comprobar si comparten fila o diagonal
        if (state[i] == state[j] || abs(state[i] - state[j]) == (j - i)) {
            return 0; // Conflicto
        }
    }
    return 1; // Posición segura
}

// Función recursiva pura
void nqueens_seq(int n, int j, int *state, int *solutions) {
    if (n == j) {
        (*solutions)++;
        return;
    }
    
    // Probar cada fila 'i' para la columna actual 'j'
    for (int i = 0; i < n; i++) {
        state[j] = i;
        if (ok(j, state)) {
            nqueens_seq(n, j + 1, state, solutions);
        }
    }
}

int main(int argc, char *argv[]) {
    if (argc != 2) {
        printf("Uso: %s <numero_reinas>\n", argv[0]);
        return 1;
    }

    int n = atoi(argv[1]);
    int *state = (int *)malloc(n * sizeof(int));
    int solutions = 0;
    struct timeval inicio, fin;

    // Medición de tiempo
    gettimeofday(&inicio, NULL);
    
    nqueens_seq(n, 0, state, &solutions);
    
    gettimeofday(&fin, NULL);
    double tiempo = (fin.tv_sec - inicio.tv_sec) + (fin.tv_usec - inicio.tv_usec) / 1000000.0;

    printf("Soluciones para %d Reinas: %d\n", n, solutions);
    printf("Tiempo secuencial: %f segundos\n", tiempo);

    free(state);
    return 0;
}