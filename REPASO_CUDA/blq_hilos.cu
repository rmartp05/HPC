#include <stdio.h>
#include <stdlib.h>
#include <cuda_runtime.h>

#define N 1000
#define THREADS_PER_BLOCK 256

__global__ void add(int *a, int *b, int *c, int n) {
    // 1. Calcula 'index' usando threadIdx.x, blockIdx.x y blockDim.x
    // 2. Comprueba con un 'if' que index < n antes de hacer c[index] = a[index] + b[index]
    int index = threadIdx.x + blockIdx.x * blockDim.x;
    if(index < n){
        c[index] = a[index] + b[index];
    }
    
}

int main(void) {
    int *a, *b, *c;
    int *d_a, *d_b, *d_c;
    int size = N * sizeof(int);

    a = (int *)malloc(size);
    b = (int *)malloc(size);
    c = (int *)malloc(size);
    for (int i = 0; i < N; i++) { a[i] = i; b[i] = 1; }

    cudaMalloc((void**)&d_a, size);
    cudaMalloc((void**)&d_b, size);
    cudaMalloc((void**)&d_c, size);

    cudaMemcpy(d_a, a, size, cudaMemcpyHostToDevice);
    cudaMemcpy(d_b, b, size, cudaMemcpyHostToDevice);

    // 3. Lanza el kernel 'add' pasando (d_a, d_b, d_c, N)
    // Usa (N + THREADS_PER_BLOCK - 1) / THREADS_PER_BLOCK bloques y THREADS_PER_BLOCK hilos
    add<<<(N + THREADS_PER_BLOCK - 1) / THREADS_PER_BLOCK, THREADS_PER_BLOCK>>>(d_a, d_b, d_c, N);

    cudaMemcpy(c, d_c, size, cudaMemcpyDeviceToHost);

    printf("c[0] = %d, c[999] = %d\n", c[0], c[999]); // Debe dar 1 y 1000

    free(a); free(b); free(c);
    cudaFree(d_a); cudaFree(d_b); cudaFree(d_c);
    return 0;
}