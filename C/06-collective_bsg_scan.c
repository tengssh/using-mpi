#include <mpi.h>
#include <stdio.h>

int main(int argc, char **argv){
    int rank, size;
    MPI_Comm comm = MPI_COMM_WORLD;

    MPI_Init(&argc, &argv);
    MPI_Comm_rank(comm, &rank);
    MPI_Comm_size(comm, &size);

    int root = 0;

    // Collective communication: Broadcast
    int count = size;
    int buf[size];

    if (rank == root){
        printf("Rank %d (root): ", rank);
        for (int i = 0; i < count; ++i){
            buf[i] = i;
            printf("%d ", buf[i]);
        }
        printf("\n");
    }

    MPI_Bcast(&buf, count, MPI_INT, root, comm);

    if (rank != root) {
        printf("Rank %d (after Bcast): ", rank);
        for (int i = 0; i < count; ++i){
            printf("%d ", buf[i]);
        }
        printf("\n");
    }

    // Collective communication: Scatter   
    int scatter_buf;
    MPI_Scatter(buf, 1, MPI_INT, &scatter_buf, 1, MPI_INT, root, comm);
    printf("Rank %d (after Scatter): %d \n", rank, scatter_buf);

    // Collective communication: Gather
    int sendbuf = rank + 1;
    int gather_buf[size];
    MPI_Gather(&sendbuf, 1, MPI_INT, gather_buf, 1, MPI_INT, root, comm);
    if (rank == root) {
        printf("Rank %d (after Gather): ", rank);
        for (int i = 0; i < count; ++i){
            printf("%d ", gather_buf[i]);
        }
        printf("\n");
    }

    // Collective communication: Scan
    int scan_buf;
    MPI_Scan(&sendbuf, &scan_buf, 1, MPI_INT, MPI_SUM, comm);
    printf("Rank %d (after Scan, partial sum): %d \n", rank, scan_buf);

    MPI_Finalize();
    return 0;
}