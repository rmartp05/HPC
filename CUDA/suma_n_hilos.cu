#include <stdio.h>
#include <stdlib.h>

#define N 512

// kernel: N hilos en 1 solo bloque
__global__ void add(int *a, int *b, int *c) {
    // uso el indice porque todo esta en el mismo bloque
    c[threadIdx.x] = a[threadIdx.x] + b[threadIdx.x];
}

void random_ints(int *arr, int n) {
    for (int i = 0; i < n; i++) arr[i] = rand() % 100;
}

int main(void) {
    int *a, *b, *c;
    int *d_a, *d_b, *d_c;
    int size = N * sizeof(int);

    a = (int *)malloc(size); random_ints(a, N);
    b = (int *)malloc(size); random_ints(b, N);
    c = (int *)malloc(size);

    cudaMalloc((void **)&d_a, size);
    cudaMalloc((void **)&d_b, size);
    cudaMalloc((void **)&d_c, size);

    cudaMemcpy(d_a, a, size, cudaMemcpyHostToDevice);
    cudaMemcpy(d_b, b, size, cudaMemcpyHostToDevice);

    // kernel launch: 1 bloque, N hilos
    add<<<1, N>>>(d_a, d_b, d_c);

    cudaMemcpy(c, d_c, size, cudaMemcpyDeviceToHost);

    printf("Suma con 1 Bloque y N Hilos:\n");
    for(int i = 0; i < 5; i++) {
        printf("%d + %d = %d\n", a[i], b[i], c[i]);
    }

    free(a); free(b); free(c);
    cudaFree(d_a); cudaFree(d_b); cudaFree(d_c);

    return 0;
}