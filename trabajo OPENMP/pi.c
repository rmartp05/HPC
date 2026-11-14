#include <stdio.h>
#include <stdlib.h>
#include <omp.h>

int main(int argc, char *argv[]) {
    if (argc != 3) {
        printf("Uso: %s <num_rectangulos> <num_hilos>\n", argv[0]);
        return 1;
    }

    // long long porque para notar tiempos de ejecución necesitarás cientos de millones de rectángulos
    long long n = atoll(argv[1]);
    int num_hilos = atoi(argv[2]);
    
    double step = 1.0 / (double)n;
    double sum = 0.0;
    double inicio, fin;

    omp_set_num_threads(num_hilos);

    inicio = omp_get_wtime();

    // los hilos
    #pragma omp parallel
    {
        // un hilo se encarga de trocear el bucle y repartir las tareas
        #pragma omp single
        {
            // taskloop divide las iteraciones en tareas y reduction suma 'sum' sin condiciones de carrera
            #pragma omp taskloop reduction(+:sum)
            for (long long i = 1; i <= n; i++) {
                double x = ((double)i - 0.5) * step;
                sum += 4.0 / (1.0 + x * x);
            }
        }
    }

    double pi = step * sum;

    fin = omp_get_wtime();
    double tiempo = fin - inicio;

    printf("Valor aproximado de Pi: %.15f\n", pi);
    printf("Tiempo (%d hilos): %f segundos\n", num_hilos, tiempo);

    return 0;
}