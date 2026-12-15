#include <stdio.h>
#include <stdlib.h>
#include <cuda_runtime.h>

#define N 1024
#define RADIUS 3
#define BLOCK_SIZE 16

__global__ void stencil_1d(int *in, int *out) {
    // 1. Declara la memoria compartida: __shared__ int temp[BLOCK_SIZE + 2 * RADIUS];
    __shared__ int temp[BLOCK_SIZE + 2 * RADIUS];
    // 2. Calcula gindex (índice global) y lindex (threadIdx.x + RADIUS)
    int gindex = threadIdx.x + blockIdx.x * blockDim.x;
    int lindex = threadIdx.x + RADIUS;
    // 3. Copia el dato central: temp[lindex] = in[gindex];
    //    Y si (threadIdx.x < RADIUS), copia los dos halos:
    //    temp[lindex - RADIUS] = in[gindex - RADIUS];
    //    temp[lindex + BLOCK_SIZE] = in[gindex + BLOCK_SIZE];
    temp[lindex] = in[gindex];
    if (threadIdx.x < RADIUS) {
        temp[lindex - RADIUS] = in[gindex - RADIUS];
        temp[lindex + BLOCK_SIZE] = in[gindex + BLOCK_SIZE];
    }

    // 4. Sincroniza los hilos del bloque con __syncthreads();
    __syncthreads();
    // 5. Crea 'int result = 0;', suma con un bucle for desde offset = -RADIUS hasta offset <= RADIUS
    //    acumulando temp[lindex + offset], y guarda 'result' en out[gindex]
    int result = 0;
    for (int offset = -RADIUS; offset <= RADIUS; offset++) {
        result += temp[lindex + offset];
    }
    out[gindex] = result;
}

int main(void) {
    int *in, *out;
    int *d_in, *d_out;
    int size = (N + 2 * RADIUS) * sizeof(int);

    // Preparación en CPU (Host) ya hecha
    in = (int *)malloc(size);
    out = (int *)malloc(size);
    for (int i = 0; i < N + 2 * RADIUS; i++) {
        in[i] = 1;
        out[i] = 0;
    }

    // --- ESCRIBE AQUÍ LOS 5 PASOS DE CUDA ---
    // 1. Reservar memoria en GPU para d_in y d_out (tamaño 'size')
    cudaMalloc((void**)&d_in, size);
    cudaMalloc((void**)&d_out, size);
    // 2. Copiar 'in' y 'out' de Host a Device
    cudaMemcpy(&d_in, in, size, cudaMemcpyHostToDevice);
    cudaMemcpy(&d_out, out, size, cudaMemcpyHostToDevice);
    // 3. Lanzar el kernel con (N / BLOCK_SIZE) bloques y BLOCK_SIZE hilos,
    //    pasando (d_in + RADIUS, d_out + RADIUS)
    stencil_1d<<<(N + BLOCK_SIZE - 1) / BLOCK_SIZE, BLOCK_SIZE>>>(d_in + RADIUS, d_out + RADIUS);
    // 4. Copiar el resultado 'd_out' de Device a Host ('out')
    cudaMemcpy(out, d_out, size, cudaMemcpyDeviceToHost);
    // 5. Liberar d_in y d_out
    cudaFree(d_in);
    cudaFree(d_out);

    printf("out[RADIUS] = %d (debe dar 7)\n", out[RADIUS]);

    free(in); free(out);
    return 0;
}