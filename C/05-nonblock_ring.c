#include <mpi.h>
#include <stdio.h>

int main(int argc, char **argv){
    int rank, size;
    MPI_Comm comm;
    
    MPI_Init(&argc, &argv);
    comm = MPI_COMM_WORLD;
    MPI_Comm_rank(comm, &rank);
    MPI_Comm_size(comm, &size);

    // Ring topology
    int rank_up = (rank + 1) % size;
    int rank_dn = (rank - 1 + size) % size;

    // Buffers
    int send_buf = rank + 100;
    int recv_buf = -1;

    // Request handles
    MPI_Request requests[2];

    // Non-blocking receive from the lower process
    MPI_Irecv(&recv_buf, 1, MPI_INT, rank_dn, 0, comm, &requests[0]);
    printf("Rank %d: Initiating receive from rank %d\n", rank, rank_dn);

    // Non-blocking send to the upper process
    MPI_Isend(&send_buf, 1, MPI_INT, rank_up, 0, comm, &requests[1]);
    printf("Rank %d: Initiating send of %d to rank %d\n", rank, send_buf, rank_up);

    // Waiting for non-blocking operations to complete
    //MPI_Waitall(2, requests, MPI_STATUSES_IGNORE);

    MPI_Wait(&requests[0], MPI_STATUSES_IGNORE);
    printf("Rank %d: Completed receive of %d from rank %d\n", rank, recv_buf, rank_dn);

    MPI_Wait(&requests[1], MPI_STATUSES_IGNORE);
    printf("Rank %d: Completed send of %d to rank %d\n", rank, send_buf, rank_up);

    MPI_Finalize();
    return 0;
}