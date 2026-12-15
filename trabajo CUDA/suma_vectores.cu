#include <stdio.h>
#include <assert.h>
#include <cuda.h>
#include <stdlib.h>

__global__ void suma1(int* a, int* b, int* c, int N){
    int id = threadIdx.x + blockIdx.x * blockDim.x;
    if(id < N){
        c[id] = a[id] + b[id];
    }
}

__global__ void suma2(int* a, int* b, int* c, int N){
    int id = blockIdx.x;
    if(id < N){
        c[id] = a[id] + b[id];
    }
}

__global__ void suma3(int* a, int* b, int* c, int N){
    int idx = threadIdx.x + blockIdx.x * blockDim.x;
    if(idx < N){
        c[idx] = a[idx] + b[idx];
    }
}

__global__ void suma4(int* a, int* b, int* c, int N){
    int idx = threadIdx.x + blockIdx.x * blockDim.x;
    int stride = gridDim.x * blockDim.x;
    for(int i = idx; i < N; i += stride){
        c[i] = a[i] + b[i];
    }
}

int main(int argc, char** argv){
    // Leer N y BLOCK_SIZE de la terminal (o usar valores por defecto)
    int N = (argc > 1) ? atoi(argv[1]) : 1024;
    int BLOCK_SIZE = (argc > 2) ? atoi(argv[2]) : 256;

    size_t size = (size_t)N * sizeof(int);
    int *a, *b, *c;
    int *d_a, *d_b, *d_c;

    a = (int*)malloc(size);
    b = (int*)malloc(size);
    c = (int*)malloc(size);

    cudaMalloc((void**)&d_a, size);
    cudaMalloc((void**)&d_b, size);
    cudaMalloc((void**)&d_c, size);

    for(int i = 0; i < N; i++){
        a[i] = 1;
        b[i] = 2;
    }

    cudaMemcpy(d_a, a, size, cudaMemcpyHostToDevice);
    cudaMemcpy(d_b, b, size, cudaMemcpyHostToDevice);

    cudaEvent_t start, stop;
    cudaEventCreate(&start);
    cudaEventCreate(&stop);
    float ms = 0.0f;

    printf("=== SUMA DE VECTORES 1D (N = %d, BLOCK_SIZE = %d) ===\n", N, BLOCK_SIZE);

    // --- Versión 1: 1 bloque con N hilos ---
    cudaMemset(d_c, 0, size);
    cudaEventRecord(start);
    suma1<<<1, N>>>(d_a, d_b, d_c, N);
    cudaError_t err = cudaGetLastError();
    if(err != cudaSuccess){
        printf("[V1 - 1 bloque, N hilos]      No soportado (%s)\n", cudaGetErrorString(err));
    } else {
        cudaEventRecord(stop);
        cudaEventSynchronize(stop);
        cudaEventElapsedTime(&ms, start, stop);
        cudaMemcpy(c, d_c, size, cudaMemcpyDeviceToHost);
        printf("[V1 - 1 bloque, N hilos]      c[0]=%d, c[%d]=%d | Tiempo: %.4f ms\n", c[0], N-1, c[N-1], ms);
    }

    // --- Versión 2: N bloques con 1 hilo ---
    cudaMemset(d_c, 0, size);
    cudaEventRecord(start);
    suma2<<<N, 1>>>(d_a, d_b, d_c, N);
    cudaEventRecord(stop);
    cudaEventSynchronize(stop);
    cudaEventElapsedTime(&ms, start, stop);
    cudaMemcpy(c, d_c, size, cudaMemcpyDeviceToHost);
    printf("[V2 - N bloques, 1 hilo]      c[0]=%d, c[%d]=%d | Tiempo: %.4f ms\n", c[0], N-1, c[N-1], ms);

    // --- Versión 3: Varios bloques ---
    cudaMemset(d_c, 0, size);
    cudaEventRecord(start);
    suma3<<<(N + BLOCK_SIZE - 1) / BLOCK_SIZE, BLOCK_SIZE>>>(d_a, d_b, d_c, N);
    cudaEventRecord(stop);
    cudaEventSynchronize(stop);
    cudaEventElapsedTime(&ms, start, stop);
    cudaMemcpy(c, d_c, size, cudaMemcpyDeviceToHost);
    printf("[V3 - Varios bloques]         c[0]=%d, c[%d]=%d | Tiempo: %.4f ms\n", c[0], N-1, c[N-1], ms);

    // --- Versión 4: Grid-Stride ---
    cudaMemset(d_c, 0, size);
    cudaEventRecord(start);
    suma4<<<32, BLOCK_SIZE>>>(d_a, d_b, d_c, N);
    cudaEventRecord(stop);
    cudaEventSynchronize(stop);
    cudaEventElapsedTime(&ms, start, stop);
    cudaMemcpy(c, d_c, size, cudaMemcpyDeviceToHost);
    printf("[V4 - Grid-Stride (32 blq)]   c[0]=%d, c[%d]=%d | Tiempo: %.4f ms\n", c[0], N-1, c[N-1], ms);

    cudaEventDestroy(start);
    cudaEventDestroy(stop);

    free(a); cudaFree(d_a);
    free(b); cudaFree(d_b);
    free(c); cudaFree(d_c);

    return 0;
}