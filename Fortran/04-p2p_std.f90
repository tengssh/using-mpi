program p2p_std
    use mpi
    implicit none
    integer :: rank, size, ierror
    integer :: x, y
    integer :: status(MPI_STATUS_SIZE)

    call MPI_Init(ierror)
    call MPI_Comm_rank(MPI_COMM_WORLD, rank, ierror)
    call MPI_Comm_size(MPI_COMM_WORLD, size, ierror)

    ! Standard Send/Probe/Recv
    if (mod(rank, 2) == 0 .and. rank + 1 < size) then
        x = 101
        call MPI_Send(x, 1, MPI_INT, rank + 1, 0, MPI_COMM_WORLD, ierror)
        write(*,*) "Rank ",rank,": Sending value ", x, " to ", rank + 1, " with tag 0"
        call MPI_Probe(MPI_ANY_SOURCE, MPI_ANY_TAG, MPI_COMM_WORLD, status, ierror)
        write(*,*) "Rank ",rank,": Probing message from source ", status(MPI_SOURCE), &
                   " with tag ", status(MPI_TAG)
        call MPI_Recv(y, 1, MPI_INT, status(MPI_SOURCE), MPI_ANY_TAG, MPI_COMM_WORLD, status, ierror)
        write(*,*) "Rank ",rank,": Received message from source ", status(MPI_SOURCE), &
                   " with value ", y, " and tag ", status(MPI_TAG)
    else if (mod(rank, 2) == 1 .and. rank - 1 >= 0) then
        call MPI_Probe(MPI_ANY_SOURCE, MPI_ANY_TAG, MPI_COMM_WORLD, status, ierror)
        write(*,*) "Rank ",rank,": Probing message from source ", status(MPI_SOURCE), &
                   " with tag ", status(MPI_TAG)
        call MPI_Recv(y, 1, MPI_INT, status(MPI_SOURCE), MPI_ANY_TAG, MPI_COMM_WORLD, status, ierror)
        write(*,*) "Rank ",rank,": Received message from source ", status(MPI_SOURCE), &
                   " with value ", y, " and tag ", status(MPI_TAG)
        x = 42
        call MPI_Send(x, 1, MPI_INT, rank - 1, 0, MPI_COMM_WORLD, ierror)
        write(*,*) "Rank ",rank,": Sending value ", x, " to ", rank - 1, " with tag 0"
    end if

    call MPI_Finalize(ierror)
end program p2p_std