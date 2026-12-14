program nonblock
    use mpi_f08
    implicit none

    integer :: rank, size, ierr
    integer :: send_buf, recv_buf
    integer :: rank_up, rank_dn
    type(MPI_Request), dimension(2) :: requests

    call MPI_Init(ierr)
    call MPI_Comm_rank(MPI_COMM_WORLD, rank, ierr)
    call MPI_Comm_size(MPI_COMM_WORLD, size, ierr)

    ! Ring topology
    rank_up = mod(rank + 1, size)
    rank_dn = mod(rank - 1 + size, size)

    ! Buffers
    send_buf = rank + 100
    recv_buf = -1

    ! Non-blocking receive from the lower process
    call MPI_Irecv(recv_buf, 1, MPI_INTEGER, rank_dn, 0, MPI_COMM_WORLD, requests(1), ierr)
    write(*,*) "Rank ", rank, ": Initiating receive from rank ", rank_dn

    ! Non-blocking send to the upper process
    call MPI_Isend(send_buf, 1, MPI_INTEGER, rank_up, 0, MPI_COMM_WORLD, requests(2), ierr)
    write(*,*) "Rank ", rank, ": Initiating send of ", send_buf, " to rank ", rank_up
    
    ! Waiting for non-blocking operations to complete
    !call MPI_Waitall(2, requests, MPI_STATUSES_IGNORE, ierr)

    call MPI_Wait(requests(1), MPI_STATUSES_IGNORE, ierr)
    write(*,*) "Rank ", rank, ": Completed receive of ", recv_buf, " from rank ", rank_dn

    call MPI_Wait(requests(2), MPI_STATUSES_IGNORE, ierr)
    write(*,*) "Rank ", rank, ": Completed send of ", send_buf, " to rank ", rank_up

    call MPI_Finalize(ierr)
end program nonblock