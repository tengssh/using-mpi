#include <mpi.h> // MPI header file
#include <stdio.h>

int main(int argc, char **argv){
    int rank, size;
    int namelen;
    char procname[MPI_MAX_PROCESSOR_NAME];

    // Initialize MPI
    //MPI_Init(&argc, &argv);
    MPI_Init(NULL, NULL);

    // Get rank and size of the communicator
    MPI_Comm_rank(MPI_COMM_WORLD, &rank);
    MPI_Comm_size(MPI_COMM_WORLD, &size);

    // Get processor name
    MPI_Get_processor_name(procname, &namelen);
    printf("Hello World from process %d of %d on machine %s\n", rank, size, procname);

    // Finalize MPI
    MPI_Finalize();
    return MPI_SUCCESS;
}