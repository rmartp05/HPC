#include <stdio.h>
#include <cuda_runtime.h>

// 1. Escribe la función __device__ int factorial(int x)
//    (Si x == 0 devuelve 1; si no, devuelve x * factorial(x - 1))
__device__ int factorial(int x){
    for(int i = x-1; i > 0; i--){
        x *= i;
    }
    return x;
}

// 2. Escribe el kernel __global__ void calcular_factoriales(int *v, int n)
__global__ void calcular_fact(int *v, int n){
    int id = threadIdx.x + blockIdx.x * blockDim.x;
    if(id < n){
        v[id] = factorial(id);
    }
}

int main(void) {
    int n = 10;
    int h_v[10];
    int *d_v;
    size_t size = n * sizeof(int);

    // 3. Reserva memoria en la GPU para d_v (cudaMalloc)
    cudaMalloc((void**)&d_v, size);
    // 4. Lanza el kernel con bloques de 4 hilos (usa el redondeo hacia arriba para los bloques)
    calcular_fact<<<(n + 4 - 1) / 4, 4>>>(d_v, n);
    // 5. Copia el resultado desde d_v hacia h_v (cudaMemcpyDeviceToHost)
    cudaMemcpy(h_v, d_v, size, cudaMemcpyDeviceToHost);
    // 6. Libera d_v (cudaFree)
    cudaFree(d_v);

    // Imprimir resultados (ya hecho)
    for (int i = 0; i < n; i++) {
        printf("%d! = %d\n", i, h_v[i]);
    }
    return 0;
}