#include <stdio.h>
#include <stdlib.h>
#include <sys/time.h>

// funcion recursiva para calcular el n-ésimo número de fibonacci
long long fib(int n) {
    if (n < 2) {
        return n;
    }
    return fib(n - 1) + fib(n - 2);
}

int main(int argc, char *argv[]) {
    if (argc != 2) {
        printf("Uso: %s <numero>\n", argv[0]);
        return 1;
    }

    int n = atoi(argv[1]);
    struct timeval inicio, fin;

    // tiempo justo antes de empezar a calcular
    gettimeofday(&inicio, NULL);

    long long resultado = fib(n);

    // tiempo justo al terminar
    gettimeofday(&fin, NULL);

    // calcular la diferencia de tiempo en segundos
    double tiempo = (fin.tv_sec - inicio.tv_sec) + (fin.tv_usec - inicio.tv_usec) / 1000000.0;

    printf("Fibonacci(%d) = %lld\n", n, resultado);
    printf("Tiempo secuencial: %f segundos\n", tiempo);

    return 0;
}