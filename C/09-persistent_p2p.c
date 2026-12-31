#include <mpi.h>
#include <stdio.h>

int main(int argc, char **argv){
    int rank, size;
    double t_start, t_end;
    MPI_Comm comm;
    MPI_Request request[2];

    MPI_Init(&argc, &argv);
    comm = MPI_COMM_WORLD;
    MPI_Comm_size(comm, &size);
    MPI_Comm_rank(comm, &rank);

    // Ring topology
    int rank_left = (rank - 1 + size) % size;
    int rank_right = (rank + 1) % size;

    // Product init -> ans = buf_s ** n_iter
    int n_iter = 15;
    long long ans;
    int buf_s, buf_r;
    
    // Standard Send/Recv
    ans = 1;
    buf_s = 2, buf_r = -1;
    t_start = MPI_Wtime();
    for (int i = 0; i < n_iter; ++i){
        MPI_Sendrecv(&buf_s, 1, MPI_INT, rank_left, 0,
                     &buf_r, 1, MPI_INT, rank_right, 0, comm, MPI_STATUS_IGNORE);
        ans = ans * buf_r;
    }
    t_end = MPI_Wtime();
    printf("[Standard]\t");
    printf("Rank %d: %d^%d = %lld (in %f seconds)\n", rank, buf_s, n_iter, ans, t_end - t_start);

    // Persistent Send/Recv
    ans = 1;
    buf_s = 2, buf_r = -1;
    t_start = MPI_Wtime();
    MPI_Send_init(&buf_s, 1, MPI_INT, rank_left, 1, comm, &request[0]);
    MPI_Recv_init(&buf_r, 1, MPI_INT, rank_right, 1, comm, &request[1]);
    for (int i = 0; i < n_iter; ++i){
        MPI_Start(&request[0]);
        MPI_Start(&request[1]);
        MPI_Waitall(2, request, MPI_STATUS_IGNORE);
        ans = ans * buf_r;
    }
    MPI_Request_free(&request[0]);
    MPI_Request_free(&request[1]);
    t_end = MPI_Wtime();
    printf("[Persistent]\t");
    printf("Rank %d: %d^%d = %lld (in %f seconds)\n", rank, buf_s, n_iter, ans, t_end - t_start);
    
    MPI_Finalize();
    return 0;
}