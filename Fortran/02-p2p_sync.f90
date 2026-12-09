program p2p_sync
    use mpi
    implicit none
    integer :: rank, size, ierror, tag
    integer, dimension(3) :: x_send0, x_recv1
    integer :: x_send2, x_recv3
    integer, dimension(MPI_STATUS_SIZE) :: status
    integer :: count

    ! Initialize MPI
    call MPI_Init(ierror)
    call MPI_Comm_rank(MPI_COMM_WORLD, rank, ierror)
    call MPI_Comm_size(MPI_COMM_WORLD, size, ierror)

    ! Send/Receive (synchronous)
    if (rank == 0) then
        x_send0 = [1, 2, 3]
        call MPI_Ssend(x_send0, 3, MPI_INTEGER, 1, 0, MPI_COMM_WORLD, ierror)
        write(*,*) "Send array from rank ", rank
    else if (rank == 1) then
        call MPI_Recv(x_recv1, 3, MPI_INTEGER, 0, 0, MPI_COMM_WORLD, status, ierror)
        call MPI_Get_count(status, MPI_INTEGER, count, ierror)
        write(*,*) "Received array(count=", count, ") on rank ", rank, " from rank ", status(MPI_SOURCE), &
                   " with tag=", status(MPI_TAG)
    else if (rank == 2) then
        x_send2 = 101
        call MPI_Ssend(x_send2, 1, MPI_INTEGER, 3, 1, MPI_COMM_WORLD, ierror)
        write(*,*) "Send scalar from rank ", rank
    else if (rank == 3) then
        call MPI_Recv(x_recv3, 1, MPI_INTEGER, 2, 1, MPI_COMM_WORLD, status, ierror)
        call MPI_Get_count(status, MPI_INTEGER, count, ierror)
        write(*,*) "Received scalar(count=", count, ") on rank ", rank, " from rank ", status(MPI_SOURCE), &
                   " with tag=", status(MPI_TAG)
    end if

    ! Finalize MPI
    call MPI_Finalize(ierror)
end program p2p_sync