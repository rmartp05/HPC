#include <mpi.h>
#include <stdio.h>

#define N 4

int main(int argc, char** argv){
    MPI_Init(&argc, &argv);

    int rank, size;
    MPI_Comm_rank(MPI_COMM_WORLD, &rank);
    MPI_Comm_size(MPI_COMM_WORLD, &size);

    if(rank == 0){
        int m[N][N];
        for(int i = 0; i < N; i++){
            for(int j = 0; j < N; j++){
                m[i][j] = i * N + j;
            }
        }

        MPI_Datatype tipo_diagonal;
        // N bloques de 1 elemento, con un desplazamiento de N+1 entre cada bloque
        MPI_Type_vector(N, 1, N + 1, MPI_INT, &tipo_diagonal);
        MPI_Type_commit(&tipo_diagonal);

        for(int p = 1; p < size; p++){
            MPI_Send(m, 1, tipo_diagonal, p, 0, MPI_COMM_WORLD);
        }

        MPI_Type_free(&tipo_diagonal);
    }else{
        int diagonal_recibida[N];
        MPI_Recv(diagonal_recibida, N, MPI_INT, 0, 0, MPI_COMM_WORLD, MPI_STATUS_IGNORE);

        printf("Proceso %d - Diagonal: ", rank);
        for (int i = 0; i < N; i++) {
            printf("%d ", diagonal_recibida[i]);
        }
        printf("\n");
    }

    MPI_Finalize();
    return 0;

}