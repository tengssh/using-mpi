#include <mpi.h>
#include <stdio.h>
#include <stdlib.h>

int main(int argc, char **argv){
    int rank, size;
    MPI_Comm comm;
    MPI_Status status;
    int count;
    int x_send0[3] = {1, 2, 3};
    int x_recv1[3];
    int x_send2 = 101;
    int x_recv3;
    
    // Initialize MPI
    MPI_Init(&argc, &argv);
    comm = MPI_COMM_WORLD;

    // Get rank, size
    MPI_Comm_rank(comm, &rank);
    MPI_Comm_size(comm, &size);

    if(size != 4){
        printf("This program is meant to be run with 4 processes.\n");
        MPI_Abort(comm, EXIT_FAILURE);
    }

    // Send/Receive (asynchronous)
    if (rank == 0){
        // Attach buffer (array)
        int buffer_size = MPI_BSEND_OVERHEAD + sizeof(x_send0);
        char* buffer_attached = (char*)malloc(buffer_size);
        MPI_Buffer_attach(buffer_attached, buffer_size);
        printf("Attach buffer size of (%d + %d = %d) bytes on rank %d\n", MPI_BSEND_OVERHEAD, (int)sizeof(x_send0), buffer_size, rank);
        // Buffered send (array)
        MPI_Bsend(x_send0, 3, MPI_INT, 1, 0, comm);
        printf("Send array from rank %d\n", rank);
        // Detach buffer
        MPI_Buffer_detach(&buffer_attached, &buffer_size);
        free(buffer_attached);
        printf("Detach & free buffer on rank %d\n", rank);
    } else if (rank == 1){
        MPI_Recv(x_recv1, 3, MPI_INT, MPI_ANY_SOURCE, MPI_ANY_TAG, comm, &status);
        MPI_Get_count(&status, MPI_INT, &count);
        printf("Received array(count=%d) on rank %d from rank %d with tag=%d\n", count, rank, status.MPI_SOURCE, status.MPI_TAG);
    } else if (rank == 2){
        // Attach buffer (scalar)
        int buffer_size = MPI_BSEND_OVERHEAD + sizeof(x_send2);
        char* buffer_attached = (char*)malloc(buffer_size);
        MPI_Buffer_attach(buffer_attached, buffer_size);
        printf("Attach buffer size of (%d + %d = %d) bytes on rank %d\n", MPI_BSEND_OVERHEAD, (int)sizeof(x_send2), buffer_size, rank);
        // Buffered send (scalar)
        MPI_Bsend(&x_send2, 1, MPI_INT, 3, 1, comm);
        printf("Send scalar from rank %d\n", rank);
        // Detach buffer
        MPI_Buffer_detach(&buffer_attached, &buffer_size);
        free(buffer_attached);
        printf("Detach & free buffer on rank %d\n", rank);
    } else if (rank == 3){
        MPI_Recv(&x_recv3, 1, MPI_INT, MPI_ANY_SOURCE, MPI_ANY_TAG, comm, &status);
        MPI_Get_count(&status, MPI_INT, &count);
        printf("Received array(count=%d) on rank %d from rank %d with tag=%d\n", count, rank, status.MPI_SOURCE, status.MPI_TAG);
    }

    // Finalize MPI
    MPI_Finalize();
    return MPI_SUCCESS;
}