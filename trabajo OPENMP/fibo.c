#include <stdio.h>
#include <stdlib.h>
#include <sys/time.h>
#include <omp.h>

long long fib_seq(int n) {
    if (n < 2){
        return n;
    }
    return fib_seq(n-1) + fib_seq(n-2);
}

// funcion recursiva para calcular el n-ésimo número de fibonacci
long long fib(int n, int cutoff) {
    long long x, y;
    
    if (n < cutoff) {
        return fib_seq(n);
    }

    // calcular fib(n-1) y fib(n-2) en paralelo, creo dos task donde cada una calcula una de las variables y las junto esperando con el wait
    #pragma omp task shared(x)
    x = fib(n-1, cutoff);
    
    #pragma omp task shared(y)
    y = fib(n-2, cutoff);
    
    #pragma omp taskwait
    return x + y;
}

int main(int argc, char *argv[]) {
    // Corregido a 3 argumentos (nombre_programa, numero, num_hilos)
    if (argc != 4) {
        printf("Uso: %s <numero> <num_hilos> <cutoff>\n", argv[0]);
        return 1;
    }

    int n = atoi(argv[1]);
    int num_hilos = atoi(argv[2]);
    int cutoff = atoi(argv[3]);
    double inicio, fin;
    long long resultado; // saco la variable fuera para que el printf final pueda verla

    omp_set_num_threads(num_hilos);

    // tiempo justo antes de empezar a calcular
    inicio = omp_get_wtime();

    //deberia de ser region paralela pero con 1 solo hilo que se meta porque sino se nos liara y con un hilo que cree mas cuando los necesite nos ira mejor
    #pragma omp parallel
    {
        #pragma omp single
        {
            resultado = fib(n, cutoff);
        }
    }
    
    // tiempo justo al terminar
    fin = omp_get_wtime();

    // calcular la diferencia de tiempo en segundos
    double tiempo = (fin - inicio);

    printf("Fibonacci(%d) = %lld\n", n, resultado);
    printf("Tiempo paralelo (%d hilos): %f segundos\n", num_hilos, tiempo);

    return 0;
}