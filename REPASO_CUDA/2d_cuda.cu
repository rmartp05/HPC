#include <stdio.h>
#include <stdlib.h>
#include <cuda_runtime.h>

// 1. Completa el kernel 2D
__global__ void sumar_matriz(int *mat, int *suma, int filas, int cols) {
    // - Calcula 'col' (con .x) y 'row' (con .y)
    // - Comprueba que (row < filas && col < cols)
    // - Llama a atomicAdd(suma, mat[row * cols + col]);
    int col = threadIdx.x + blockIdx.x * blockDim.x;
    int row = threadIdx.y + blockIdx.y * blockDim.y;
    if(row < filas && col < cols){
        atomicAdd(suma, mat[row * cols + col]);
    }
}

int main(void) {
    int filas, cols;
    printf("Introduce numero de filas: ");
    scanf("%d", &filas);
    printf("Introduce numero de columnas: ");
    scanf("%d", &cols);

    int total_elementos = filas * cols;
    size_t size = total_elementos * sizeof(int);

    // Reserva e inicialización en CPU (ya hecho)
    int *h_mat = (int *)malloc(size);
    int h_suma = 0;
    for (int i = 0; i < total_elementos; i++) {
        h_mat[i] = 1; // Si todo son 1s, la suma debe dar filas * cols
    }

    int *d_mat, *d_suma;

    // 2. Reserva memoria en GPU para d_mat (tamaño 'size') y d_suma (tamaño 'sizeof(int)')
    cudaMalloc((void**)&d_mat, size);
    cudaMalloc((void**)&d_suma, sizeof(int));
    // 3. Copia h_mat -> d_mat y &h_suma -> d_suma (para inicializar el acumulador a 0)
    cudaMemcpy(d_mat, h_mat, size, cudaMemcpyHostToDevice);
    cudaMemcpy(d_suma, &h_suma, size, cudaMemcpyHostToDevice);
    // 4. Define dim3 block(16, 16) y dim3 grid((cols + 15) / 16, (filas + 15) / 16)
    //    y lanza el kernel sumar_matriz<<<grid, block>>>(d_mat, d_suma, filas, cols)
    dim3 block(16,16);
    dim3 grid((cols + 15) / 16, (filas + 15) / 16);
    sumar_matriz<<<grid, block>>>(d_mat, d_suma, filas, cols);
    // 5. Copia el resultado desde d_suma hacia &h_suma (cudaMemcpyDeviceToHost)
    cudaMemcpy(h_suma, d_suma, size, cudaMemcpyDeviceToHost);
    // 6. Libera d_mat y d_suma con cudaFree
    cudaFree(d_mat);
    cudaFree(d_suma);

    printf("Suma total = %d (esperado: %d)\n", h_suma, total_elementos);

    free(h_mat);
    return 0;
}