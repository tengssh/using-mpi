program collective_bsg_scan
    use mpi
    implicit none

    integer :: rank, size, comm, ierr
    integer :: i, count, root
    integer, dimension(:), allocatable :: buf
    integer :: scatter_buf, sendbuf, scan_buf
    integer, dimension(:), allocatable :: gather_buf

    call MPI_Init(ierr)
    comm = MPI_COMM_WORLD
    call MPI_Comm_rank(comm, rank, ierr)
    call MPI_Comm_size(comm, size, ierr)

    root = 0

    ! Collective communication: Broadcast
    count = size
    allocate(buf(size), stat=ierr)

    if (rank == root) then
        write(*, "(a, i0, a)", advance="no") "Rank ", rank, " (root):"
        do i = 1, count
            buf(i) = i - 1
            write(*, "(1x, i0)", advance="no") buf(i)
        end do
        write(*,*)
    end if

    call MPI_Bcast(buf, count, MPI_INTEGER, root, comm, ierr)

    if (rank /= root) then
        write(*, "(a, i0, a)", advance="no") "Rank ", rank, " (after Bcast): "
        do i = 1, count
            write(*, "(1x, i0)", advance="no") buf(i)
        end do
        write(*,*)
    end if

    ! Collective communication: Scatter
    call MPI_Scatter(buf, 1, MPI_INTEGER, scatter_buf, 1, MPI_INTEGER, root, comm, ierr)
    write(*, "(a, i0, a, i0)") "Rank ", rank, " (after Scatter): ", scatter_buf

    ! Collective communication: Gather
    sendbuf = rank + 1
    allocate(gather_buf(size), stat=ierr)
    call MPI_Gather(sendbuf, 1, MPI_INTEGER, gather_buf, 1, MPI_INTEGER, root, comm, ierr)
    if (rank == root) then
        write(*, '(a, i0, a)', advance="no") "Rank ", rank, " (after Gather): "
        do i = 1, count
            write(*, '(1x, i0)', advance="no") gather_buf(i)
        end do
        write(*,*)
    end if

    ! Collective communication: Scan
    call MPI_Scan(sendbuf, scan_buf, 1, MPI_INTEGER, MPI_SUM, comm, ierr)
    write(*, "(a, i0, a, i0)") "Rank ", rank, " (after Scan, partial sum): ", scan_buf

    call MPI_Finalize(ierr)
end program collective_bsg_scan