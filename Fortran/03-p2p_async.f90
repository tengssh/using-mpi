program p2p_async
    use mpi
    implicit none
    integer :: rank, size, ierror, comm, count
    integer, dimension(3) :: x_send0, x_recv1
    integer :: x_send2, x_recv3
    integer, dimension(MPI_STATUS_SIZE) :: status
    character(len=1), allocatable :: buffer_attached(:)
    integer :: buffer_size, detached_size

    ! Initialize MPI
    call MPI_Init(ierror)
    comm = MPI_COMM_WORLD

    ! Get rank, size
    call MPI_Comm_rank(comm, rank, ierror)
    call MPI_Comm_size(comm, size, ierror)
    
    if (size /= 4) then
        print *, "This program is meant to be run with 4 processes."
        call MPI_Finalize(ierror)
        stop
    end if

    ! Send/Receive (asynchronous)
    if (rank == 0) then
        ! Attach buffer (array)
        buffer_size = MPI_BSEND_OVERHEAD + 3 * storage_size(x_send0(1)) / 8
        allocate(buffer_attached(buffer_size))
        call MPI_Buffer_attach(buffer_attached, buffer_size, ierror)
        write(*, *) "Attach buffer size of (", MPI_BSEND_OVERHEAD, " + ", &
            3 * storage_size(x_send0(1)) / 8, " = ", buffer_size, &
            ") bytes on rank ", rank
        ! Buffered send (array)
        call MPI_Bsend(x_send0, 3, MPI_INT, 1, 0, comm, ierror)
        write(*,*) "Send array from rank ", rank
        ! Detach buffer
        call MPI_Buffer_detach(buffer_attached, detached_size, ierror)
        deallocate(buffer_attached)
        write(*,*) "Detach & free buffer on rank ", rank
    else if (rank == 1) then
        call MPI_Recv(x_recv1, 3, MPI_INT, MPI_ANY_SOURCE, MPI_ANY_TAG, comm, status, ierror)
        call MPI_Get_count(status, MPI_INT, count, ierror)
        write(*,*) "Received array(count=", count, ") on rank ", rank, " from rank ", status(MPI_SOURCE), &
                   " with tag=", status(MPI_TAG)
    else if (rank == 2) then
        ! Attach buffer (scalar)
        buffer_size = MPI_BSEND_OVERHEAD + storage_size(x_send2) / 8
        allocate(buffer_attached(buffer_size))
        call MPI_Buffer_attach(buffer_attached, buffer_size, ierror)
        write(*, *) "Attach buffer size of (", MPI_BSEND_OVERHEAD, " + ", &
            storage_size(x_send2) / 8, " = ", buffer_size, &
            ") bytes on rank ", rank
        ! Buffered send (scalar)
        call MPI_Bsend(x_send2, 1, MPI_INT, 3, 1, comm, ierror)
        write(*,*) "Send scalar from rank ", rank
        ! Detach buffer
        call MPI_Buffer_detach(buffer_attached, detached_size, ierror)
        deallocate(buffer_attached)
        write(*,*) "Detach & free buffer on rank ", rank
    else if (rank == 3) then
        call MPI_Recv(x_recv3, 1, MPI_INT, MPI_ANY_SOURCE, MPI_ANY_TAG, comm, status, ierror)
        call MPI_Get_count(status, MPI_INT, count, ierror)
        write(*,*) "Received scalar(count=", count, ") on rank ", rank, " from rank ", status(MPI_SOURCE), &
                   " with tag=", status(MPI_TAG)
    end if
    
    ! Finalize MPI
    call MPI_Finalize(ierror)
end program p2p_async