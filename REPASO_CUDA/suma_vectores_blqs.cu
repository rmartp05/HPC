#include <stdio.h>
#include <stdlib.h>
#include <cuda_runtime.h>

#define N 512

__global__ void add(int *a, int *b, int *c) {
    // 1. Cada bloque suma su posición correspondiente usando blockIdx.x
    int idx = blockIdx.x;
    c[idx] = a[idx] + b[idx];
}

int main(void) {
    int *a, *b, *c;               // Punteros para CPU (Host)
    int *d_a, *d_b, *d_c;         // Punteros para GPU (Device)
    int size = N * sizeof(int);

    // Reserva e inicialización en CPU (ya hecho)
    a = (int *)malloc(size);
    b = (int *)malloc(size);
    c = (int *)malloc(size);
    for (int i = 0; i < N; i++) {
        a[i] = i;
        b[i] = i * 2;
    }

    // 2. Reserva memoria en GPU para d_a, d_b y d_c (usa cudaMalloc)
    cudaMalloc((void**)&d_a, size);
    cudaMalloc((void**)&d_b, size);
    cudaMalloc((void**)&d_c, size);

    // 3. Copia los vectores 'a' y 'b' de CPU a GPU (recuerda: sin '&' porque ya son punteros)
    cudaMemcpy(d_a, a, size, cudaMemcpyHostToDevice);
    cudaMemcpy(d_b, b, size, cudaMemcpyHostToDevice);

    // 4. Lanza el kernel 'add' con N bloques y 1 hilo por bloque, y luego copia 'd_c' a 'c'
    add<<<N,1>>>(d_a, d_b, d_c);
    cudaMemcpy(c, d_c, size, cudaMemcpyDeviceToHost);
    

    printf("c[0] = %d, c[10] = %d, c[511] = %d\n", c[0], c[10], c[511]);

    // Liberar memoria
    free(a); free(b); free(c);
    cudaFree(d_a); cudaFree(d_b); cudaFree(d_c);
    return 0;
}