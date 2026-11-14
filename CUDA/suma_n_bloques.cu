#include <stdio.h>
#include <stdlib.h>

#define N 512

// kernel: 1 hilo por bloque
__global__ void add(int *a, int *b, int *c) {
    // uso el indice del bloque porque solo hay 1 hilo por bloque
    c[blockIdx.x] = a[blockIdx.x] + b[blockIdx.x];
}

// rellenar los vectores con randoms
void random_ints(int *arr, int n) {
    for (int i = 0; i < n; i++) arr[i] = rand() % 100;
}

int main(void) {
    int *a, *b, *c; // punteros del host
    int *d_a, *d_b, *d_c; // punteros del device
    int size = N * sizeof(int);

    // reservar memoria en el host
    a = (int *)malloc(size); random_ints(a, N);
    b = (int *)malloc(size); random_ints(b, N);
    c = (int *)malloc(size);

    // reservar memoria en la GPU (device)
    cudaMalloc((void **)&d_a, size);
    cudaMalloc((void **)&d_b, size);
    cudaMalloc((void **)&d_c, size);

    // copiar datos del host al device
    cudaMemcpy(d_a, a, size, cudaMemcpyHostToDevice);
    cudaMemcpy(d_b, b, size, cudaMemcpyHostToDevice);

    // kernel launch: N bloques, 1 hilo
    add<<<N, 1>>>(d_a, d_b, d_c);

    // copiar el resultado de vuelta al host
    cudaMemcpy(c, d_c, size, cudaMemcpyDeviceToHost);

    // imprimir los 5 primeros resultados para verificar
    printf("Suma con N Bloques y 1 Hilo:\n");
    for(int i = 0; i < 5; i++) {
        printf("%d + %d = %d\n", a[i], b[i], c[i]);
    }

    // limpiar memoria
    free(a); free(b); free(c);
    cudaFree(d_a); cudaFree(d_b); cudaFree(d_c);

    return 0;
}