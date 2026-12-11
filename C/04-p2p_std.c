#include <mpi.h>
#include <stdio.h>

int main(int argc, char **argv){
    int rank, size;
    MPI_Comm comm;
    MPI_Status status;

    MPI_Init(&argc, &argv);
    comm = MPI_COMM_WORLD;
    MPI_Comm_size(comm, &size);
    MPI_Comm_rank(comm, &rank);
    
    // Standard Send/Probe/Recv
    if (rank % 2 == 0 && rank + 1 < size){
        int x = 101;
        MPI_Send(&x, 1, MPI_INT, rank + 1, 0, comm);
        printf("Rank %d: Sending value %d to %d with tag %d\n", rank, x, rank + 1, 0);
        MPI_Probe(MPI_ANY_SOURCE, MPI_ANY_TAG, comm, &status);
        printf("Rank %d: Probing message from source %d with tag %d\n", rank, status.MPI_SOURCE, status.MPI_TAG);
        int y;
        MPI_Recv(&y, 1, MPI_INT, status.MPI_SOURCE, MPI_ANY_TAG, comm, &status);
        printf("Rank %d: Received message from source %d with value %d and tag %d\n", rank, status.MPI_SOURCE, y, status.MPI_TAG);
    } else if (rank % 2 == 1 && rank - 1 >= 0){
        MPI_Probe(MPI_ANY_SOURCE, MPI_ANY_TAG, comm, &status);
        printf("Rank %d: Probing message from source %d with tag %d\n", rank, status.MPI_SOURCE, status.MPI_TAG);
        int y;
        MPI_Recv(&y, 1, MPI_INT, status.MPI_SOURCE, MPI_ANY_TAG, comm, &status);
        printf("Rank %d: Received message from source %d with value %d and tag %d\n", rank, status.MPI_SOURCE, y, status.MPI_TAG);
        int x = 42;
        MPI_Send(&x, 1, MPI_INT, rank - 1, 0, comm);
        printf("Rank %d: Sending value %d to %d with tag %d\n", rank, x, rank - 1, 0);
    }

    MPI_Finalize();
    return MPI_SUCCESS;
}