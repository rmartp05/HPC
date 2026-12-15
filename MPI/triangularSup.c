#include <mpi.h>
#include <stdio.h>
#include <stdlib.h>

#define N 4

int main(int argc, char** argv) {

    MPI_Init(&argc, &argv);
    int rank, size;
    MPI_Comm_rank(MPI_COMM_WORLD, &rank);
    MPI_Comm_size(MPI_COMM_WORLD, &size);

    int total_elem = (N * (N + 1)) / 2; // Total elements in the upper triangular matrix

    if (rank == 0){
        int m[N][N];
        int contador = 0;
        for (int i = 0; i < N; i++) {
            for (int j = 0; j < N; j++) {
                m[i][j] = contador++; // Rellena de 0 a (N*N)-1
            }
        }

        // Configurar bloques y desplazamientos para MPI_Type_indexed
        int blocklengths[N];
        int displacements[N];
        for (int i = 0; i < N; i++) {
            blocklengths[i] = N - i;       // Elementos desde la diagonal hasta el final de la fila
            displacements[i] = i * N + i;  // Posición lineal de m[i][i]
        }

        MPI_Datatype tipo_triang;
        MPI_Type_indexed(N, blocklengths, displacements, MPI_INT, &tipo_triang);
        MPI_Type_commit(&tipo_triang);

        // Enviar 1 unidad del tipo derivado a cada esclavo
        for (int p = 1; p < size; p++) {
            MPI_Send(m, 1, tipo_triang, p, 0, MPI_COMM_WORLD);
        }

        MPI_Type_free(&tipo_triang);
    }else{
        // Los esclavos reciben los datos empaquetados como un vector contiguo de enteros
        int vec_recibido[total_elem];
        MPI_Recv(vec_recibido, total_elem, MPI_INT, 0, 0, MPI_COMM_WORLD, MPI_STATUS_IGNORE);

        printf("Proceso %d recibió los elementos de la matriz triangular superior:\n", rank);
        for (int i = 0; i < total_elem; i++) {
            printf("%d ", vec_recibido[i]);
        }
        printf("\n");
    }

    MPI_Finalize();
    return 0;
}