#include <mpi.h>
#include <stdio.h>

int main(int argc, char **argv){
    int rank, size;
    int count;
    int x_send0[3] = {1, 2, 3};
    int x_recv1[3];
    int x_send2 = 101;
    int x_recv3;
    MPI_Status status;

    // Initialize MPI
    MPI_Init(&argc, &argv);

    // Get rank and size
    MPI_Comm_rank(MPI_COMM_WORLD, &rank);
    MPI_Comm_size(MPI_COMM_WORLD, &size);

    // Send/Receive (synchronous)
    if (rank == 0){
        MPI_Ssend(x_send0, 3, MPI_INT, 1, 0, MPI_COMM_WORLD);
        printf("Send array from rank %d\n", rank); 
    } else if (rank == 1){
        MPI_Recv(x_recv1, 3, MPI_INT, 0, 0, MPI_COMM_WORLD, &status);
        MPI_Get_count(&status, MPI_INT, &count);
        printf("Received array(count=%d) on rank %d from rank %d with tag=%d\n", count, rank, status.MPI_SOURCE, status.MPI_TAG);
    } else if (rank == 2){
        MPI_Ssend(&x_send2, 1, MPI_INT, 3, 1, MPI_COMM_WORLD);
        printf("Send scalar from rank %d\n", rank);
    } else if (rank == 3){
        MPI_Recv(&x_recv3, 1, MPI_INT, 2, 1, MPI_COMM_WORLD, &status);
        MPI_Get_count(&status, MPI_INT, &count);
        printf("Received array(count=%d) on rank %d from rank %d with tag=%d\n", count, rank, status.MPI_SOURCE, status.MPI_TAG);
    }

    // Finalize MPI
    MPI_Finalize();
    return MPI_SUCCESS;
}