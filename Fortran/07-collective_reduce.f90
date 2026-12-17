! Custom reduction operation
subroutine custom_sum(invec, inoutvec, len, datatype)
    use mpi
    implicit none

    integer, intent(in) :: len, datatype
    integer, intent(in) :: invec(*)
    integer, intent(inout) :: inoutvec(*)
    integer :: i

    if (datatype /= MPI_INTEGER) then
        write(*,*) "Datatype must be MPI_INTEGER!"
        return
    end if

    do i = 1, len
        inoutvec(i) = inoutvec(i) + invec(i)
    end do
end subroutine custom_sum

program collective_reduce
    use mpi
    implicit none
    integer :: rank, size, comm, ierr, op
    integer :: i, count, root
    integer, dimension(:), allocatable :: sendbuf, recvbuf
    external :: custom_sum

    call MPI_Init(ierr)
    comm = MPI_COMM_WORLD
    call MPI_Comm_rank(comm, rank, ierr)
    call MPI_Comm_size(comm, size, ierr)

    ! Register a custom operation
    call MPI_Op_create(custom_sum, .true., op, ierr) ! .true.: commutative, .false.: otherwise

    ! Collective communication: Reduce
    root = 0
    count = 10 
    sendbuf = [1, 2, 3, 4, 5, 6, 7, 8, 9, 10]
    allocate(recvbuf(count))
    recvbuf = 0

    if (rank == root) then
        write(*, "(a, i0, a)") "Rank ", rank, ": Sendbuf"
        do i = 1, count
            sendbuf(i) = i
            write(*, "(i0, a)", advance="no") sendbuf(i), " "
        end do
        write(*,*)
    end if

    call MPI_Reduce(sendbuf, recvbuf, count, MPI_INTEGER, op, 0, comm, ierr)

    if (rank == 0) then
        write(*, "(a, i0, a)") "Rank ", rank, ": Recvbuf"
        do i = 1, count
            write(*, "(i0, a)", advance="no") recvbuf(i), " "
        end do
        write(*,*)
    end if

    call MPI_Op_free(op, ierr)
    call MPI_Finalize(ierr)
end program collective_reduce