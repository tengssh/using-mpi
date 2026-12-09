program hello_world
    use mpi   ! MPI header file

    implicit none

    integer :: rank, size, ierror
    character*(MPI_MAX_PROCESSOR_NAME) :: procname
    integer :: namelen

    ! Initialize MPI
    call MPI_Init(ierror)
    ! Get rank and size of the communicator
    call MPI_Comm_rank(MPI_COMM_WORLD, rank, ierror)
    call MPI_Comm_size(MPI_COMM_WORLD, size, ierror)

    ! Get processor name
    call MPI_Get_processor_name(procname, namelen, ierror)

    write(*,*) "Hello World from process ", rank, " of ", size, " on machine ", procname

    ! Finalize MPI
    call MPI_Finalize(ierror)
end program hello_world