#include <stdio.h>
#include <mpi.h>
#include <omp.h>

int main(int argc, char **argv)
{
    int rank, size, provided;
    MPI_Comm comm = MPI_COMM_WORLD;

    // Initialize MPI + OpenMP
    MPI_Init_thread(&argc, &argv, MPI_THREAD_MULTIPLE, &provided);
    MPI_Comm_rank(comm, &rank);
    MPI_Comm_size(comm, &size);

    if (rank==0){
        MPI_Query_thread(&provided);
        // 0: MPI_THREAD_SINGLE
        // 1: MPI_THREAD_FUNNELED
        // 2: MPI_THREAD_SERIALIZED
        // 3: MPI_THREAD_MULTIPLE
        printf("MPI Threead support level: %d\n", provided);
    }

    // Ring topology
    int rank_up = (rank + 1) % size;
    int rank_dn = (rank - 1 + size) % size;

    #pragma omp parallel
    {
        int send_buf, recv_buf;
        int tid = omp_get_thread_num();
        int nthreads = omp_get_num_threads();
        int tag = tid;
        send_buf = rank * 100 + tid;
        recv_buf = -1;

        int flag = 0;
        MPI_Is_thread_main(&flag);
        if (flag) {
            printf("(Rank, Thread ID): (%d, %d) (%d total threads) is MPI main thread\n",
                   rank, tid, nthreads);
        } else {
            printf("(Rank, Thread ID): (%d, %d) (%d total threads) is not MPI main thread\n",
                   rank, tid, nthreads);
        }

        if (provided == MPI_THREAD_MULTIPLE) {
            MPI_Message msg = MPI_MESSAGE_NULL;
            MPI_Status status;
            // Matched probe and receive
            MPI_Send(&send_buf, 1, MPI_INT, rank_up, tag, comm);
            printf("(Rank, Thread ID): (%d, %d) | Send: %d to (Rank, Tag): (%d, %d)\n", rank, tid, send_buf, rank_up, tag);
            MPI_Mprobe(rank_dn, tag, comm, &msg, &status);
            MPI_Mrecv(&recv_buf, 1, MPI_INT, &msg, &status);
            printf("(Rank, Thread ID): (%d, %d) | Recv: %d from (Rank, Tag): (%d, %d)\n", rank, tid, recv_buf, status.MPI_SOURCE, status.MPI_TAG);
        }
    }
    MPI_Finalize();
    return 0;
}