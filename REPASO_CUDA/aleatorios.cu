#include <stdio.h>
#include <cuda_runtime.h>
#include <curand_kernel.h>

#define N 100
#define BLOCK_SIZE 32

// 1. Completa el kernel __global__ void generar_aleatorios(float *v, int n, unsigned long seed)
__global__ void generar_aleatorios(float *v, int n, unsigned long seed) {
    int id = threadIdx.x + blockIdx.x * blockDim.x;
    if(id < n){
        curandState_t state;
        curand_init(seed, id, 0, &state);
        v[id] = curand_uniform(&state);
    }

}

int main(void) {
    float h_rand[N];
    float *d_rand;
    size_t size = N * sizeof(float);

    // 2. Reserva memoria en GPU para d_rand (cudaMalloc)
    cudaMalloc((void**)&d_rand, size);
    // 3. Lanza el kernel con redondeo hacia arriba de bloques, BLOCK_SIZE hilos,
    //    y pasando (d_rand, N, 1234)
    generar_aleatorios<<<(N + BLOCK_SIZE - 1) / BLOCK_SIZE, BLOCK_SIZE>>>(d_rand, N, 1234);
    // 4. Copia el resultado desde d_rand hacia h_rand (cudaMemcpyDeviceToHost)
    cudaMemcpy(h_rand, d_rand, size, cudaMemcpyDeviceToHost);
    // 5. Libera d_rand (cudaFree)
    cudaFree(d_rand);

    printf("Aleatorios: %.4f, %.4f, %.4f\n", h_rand[0], h_rand[1], h_rand[2]);
    return 0;
}