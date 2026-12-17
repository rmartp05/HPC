#include <stdio.h>
#include <assert.h>
#include <cuda.h>
#include <stdlib.h>

__global__ void suma1(int* a, int* b, int* c, int N){
    int idx = threadIdx.x + blockIdx.x * blockDim.x;
    int idy = threadIdx.y + blockIdx.y * blockDim.y;
    if(idx < N && idy < N){
        c[idy * N + idx] = a[idy * N + idx] + b[idy * N + idx];
    }
}

__global__ void suma2(int* a, int* b, int* c, int N){
    int idx = threadIdx.x + blockIdx.x * blockDim.x; 
    if(idx < N * N){
        for(int j = 0; j < N; j ++){
            c[idx * N + j] = a[idx * N + j] + b[idx * N + j];
        }
    }
}

__global__ void suma3(int* a, int* b, int* c, int N){
    int idx = threadIdx.x + blockIdx.x * blockDim.x;
    int idy = threadIdx.y + blockIdx.y * blockDim.y;
    int stridex = gridDim.x * blockDim.x;
    int stridey = gridDim.y * blockDim.y;
    for(int iy = idy; iy < N; iy += stridey){
        for(int ix = idx; ix < N; ix += stridex){
            c[iy * N + ix] = a[iy * N + ix] + b[iy * N + ix];
        }
    }
}

int main(int argc, char** argv){
    // Leer N y BLOCK_SIZE de la terminal (o usar valores por defecto)
    int N = (argc > 1) ? atoi(argv[1]) : 1024;
    int BLOCK_SIZE = (argc > 2) ? atoi(argv[2]) : 16;

    int *a, *b, *c;
    int *d_a, *d_b, *d_c;
    size_t size = (size_t)N * N * sizeof(int);

    a = (int*)malloc(size);
    b = (int*)malloc(size);
    c = (int*)malloc(size);

    cudaMalloc((void**)&d_a, size);
    cudaMalloc((void**)&d_b, size);
    cudaMalloc((void**)&d_c, size);

    for(int i = 0; i < N * N; i++){
        a[i] = 1;
        b[i] = 2;
    }

    cudaMemcpy(d_a, a, size, cudaMemcpyHostToDevice);
    cudaMemcpy(d_b, b, size, cudaMemcpyHostToDevice);

    dim3 grid2D((N + BLOCK_SIZE - 1) / BLOCK_SIZE, (N + BLOCK_SIZE - 1) / BLOCK_SIZE);
    dim3 block2D(BLOCK_SIZE, BLOCK_SIZE);
    int grid1D = (N * N + BLOCK_SIZE - 1) / BLOCK_SIZE;

    cudaEvent_t start, stop;
    cudaEventCreate(&start);
    cudaEventCreate(&stop);
    float ms = 0.0f;

    printf("=== SUMA DE MATRICES 2D (%dx%d, BLOCK_SIZE = %d) ===\n", N, N, BLOCK_SIZE);

    // --- Versión 1: Grid 2D (1 hilo por celda) ---
    cudaMemset(d_c, 0, size);
    cudaEventRecord(start);
    suma1<<<grid2D, block2D>>>(d_a, d_b, d_c, N);
    cudaEventRecord(stop);
    cudaEventSynchronize(stop);
    cudaEventElapsedTime(&ms, start, stop);
    cudaMemcpy(c, d_c, size, cudaMemcpyDeviceToHost);
    printf("[V1 - Grid 2D]             c[0]=%d, c[%d]=%d | Tiempo: %.4f ms\n", c[0], N*N-1, c[N*N-1], ms);

    // --- Versión 2: Grid 1D aplastado ---
    cudaMemset(d_c, 0, size);
    cudaEventRecord(start);
    suma2<<<grid1D, BLOCK_SIZE>>>(d_a, d_b, d_c, N);
    cudaEventRecord(stop);
    cudaEventSynchronize(stop);
    cudaEventElapsedTime(&ms, start, stop);
    cudaMemcpy(c, d_c, size, cudaMemcpyDeviceToHost);
    printf("[V2 - Grid 1D]             c[0]=%d, c[%d]=%d | Tiempo: %.4f ms\n", c[0], N*N-1, c[N*N-1], ms);

    // --- Versión 3: Grid 2D con Stride ---
    cudaMemset(d_c, 0, size);
    cudaEventRecord(start);
    suma3<<<dim3(16, 16), block2D>>>(d_a, d_b, d_c, N);
    cudaEventRecord(stop);
    cudaEventSynchronize(stop);
    cudaEventElapsedTime(&ms, start, stop);
    cudaMemcpy(c, d_c, size, cudaMemcpyDeviceToHost);
    printf("[V3 - Grid 2D Stride]      c[0]=%d, c[%d]=%d | Tiempo: %.4f ms\n", c[0], N*N-1, c[N*N-1], ms);

    cudaEventDestroy(start);
    cudaEventDestroy(stop);

    free(a); cudaFree(d_a);
    free(b); cudaFree(d_b);
    free(c); cudaFree(d_c);

    return 0;
}