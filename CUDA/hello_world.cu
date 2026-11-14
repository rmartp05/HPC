#include <stdio.h>

// Kernel: Se ejecuta en la GPU (Device), se llama desde la CPU (Host)
__global__ void mykernel(void) {
    // En este ejemplo inicial, el kernel está vacío y no realiza operaciones
}

int main(void) {
    // Kernel launch: Llama a la GPU para ejecutar 'mykernel' usando 1 bloque y 1 hilo
    mykernel<<<1, 1>>>();
    
    // Se ejecuta en la CPU (Host)
    printf("Hello World!\n");
    
    return 0;
}