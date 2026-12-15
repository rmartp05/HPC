#include <stdio.h>
#include <cuda_runtime.h>

__global__ void add(int *a, int *b, int *c) {
    *c = *a + *b;
}

int main(void) {
    int a = 2, b = 7, c;          // Variables en CPU (Host)
    int *d_a, *d_b, *d_c;         // Punteros para GPU (Device)
    int size = sizeof(int);

    // 1. Reserva memoria en la GPU para d_a, d_b y d_c (usa cudaMalloc)
    cudaMalloc((void**)&d_a,size);
    cudaMalloc((void**)&d_b,size);
    cudaMalloc((void**)&d_c,size);
    

    // 2. Copia los valores de 'a' y 'b' desde la CPU a la GPU (usa cudaMemcpy y &a, &b)
    cudaMemcpy(d_a, &a, size, cudaMemcpyHostToDevice);
    cudaMemcpy(d_b, &b, size, cudaMemcpyHostToDevice);

    // 3. Lanza el kernel 'add' con 1 bloque y 1 hilo
    add<<<1,1>>>(d_a, d_b, d_c);

    // 4. Copia el resultado desde 'd_c' hacia '&c' en la CPU
    cudaMemcpy(&c, d_c, size, cudaMemcpyDeviceToHost);

    printf("Resultado: %d + %d = %d\n", a, b, c);

    // 5. Libera la memoria de la GPU
    cudaFree(d_a); cudaFree(d_b); cudaFree(d_c);
    return 0;
}