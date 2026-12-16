#include <mpi.h>
#include <stdio.h>

// Custom reduction operation
void custom_sum(void *invec, void *inoutvec, int *len, MPI_Datatype *datatype){
    if (*datatype != MPI_INT){
        printf("Datatype must be MPI_INT!\n");
        return;
    }
    const int *in = (const int *)invec;
    int *inout = (int *)inoutvec;

    for (int i = 0; i < *len; ++i){
        inout[i] += in[i];
    }
}

int main(int argc, char **argv){
    int rank, size;
    MPI_Comm comm = MPI_COMM_WORLD;

    MPI_Init(&argc, &argv);
    MPI_Comm_rank(comm, &rank);
    MPI_Comm_size(comm, &size);

    // Register a custom operation
    MPI_Op op; 
    MPI_Op_create(custom_sum, 1, &op); // 1: commutative, 0: otherwise

    // Collective communication: Reduce
    int count = 10; 
    int sendbuf[10] = {1, 2, 3, 4, 5, 6, 7, 8, 9, 10};
    int recvbuf[10] = {0};

    if (rank == 0){
        printf("Rank %d: Sendbuf\n", rank);
        for (int i = 0; i < count; ++i){
            printf("%d ", sendbuf[i]);
        }
        printf("\n");
    }

    MPI_Reduce(&sendbuf[0], &recvbuf[0], count, MPI_INT, op, 0, comm);

    if (rank == 0){
        printf("Rank %d: Recvbuf\n", rank);
        for (int i = 0; i < count; ++i){
            printf("%d ", recvbuf[i]);
        }
        printf("\n");
    }

    MPI_Op_free(&op);
    MPI_Finalize();
    return 0;
}