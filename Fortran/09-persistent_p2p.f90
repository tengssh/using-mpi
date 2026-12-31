program persistent_p2p
    use mpi_f08
    use, intrinsic :: iso_fortran_env, only: int64, real64
    implicit none

    integer :: rank, size, ierr, rank_left, rank_right
    integer :: i, n_iter
    integer, asynchronous :: buf_s, buf_r
    integer(int64) :: ans
    real(real64) :: t_start, t_end
    type(MPI_Comm) :: comm
    type(MPI_Request) :: request(2)

    call MPI_Init(ierr)
    comm = MPI_COMM_WORLD
    call MPI_Comm_rank(comm, rank, ierr)
    call MPI_Comm_size(comm, size, ierr)

    ! Ring topology
    rank_left = mod(rank - 1 + size, size)
    rank_right = mod(rank + 1, size)

    ! Product init -> ans = buf_s ** n_iter
    n_iter = 15

    ! Standard Send/Recv
    ans = 1
    buf_s = 2
    buf_r = -1
    t_start = MPI_Wtime()
    do i = 1, n_iter
        call MPI_Sendrecv(buf_s, 1, MPI_INTEGER, rank_left, 0, &
                          buf_r, 1, MPI_INTEGER, rank_right, 0, &
                          comm, MPI_STATUS_IGNORE, ierr)
        ans = ans * int(buf_r, int64)
    end do
    t_end = MPI_Wtime()
    write(*, '(A, "Rank ", I0, ": ", I0, "^", I0, " = ", I0, " (in ", F0.6, " seconds)")') &
      "[Standard]" // char(9), rank, buf_s, n_iter, ans, t_end - t_start

    ! Persistent Send/Recv
    ans = 1
    buf_s = 2
    buf_r = -1
    t_start = MPI_Wtime()
    call MPI_Send_init(buf_s, 1, MPI_INTEGER, rank_left, 1, comm, request(1), ierr)
    call MPI_Recv_init(buf_r, 1, MPI_INTEGER, rank_right, 1, comm, request(2), ierr)
    do i = 1, n_iter
        call MPI_Start(request(1), ierr)
        call MPI_Start(request(2), ierr)
        call MPI_Waitall(2, request, MPI_STATUSES_IGNORE, ierr)
        ans = ans * int(buf_r, int64)
    end do
    call MPI_Request_free(request(1), ierr)
    call MPI_Request_free(request(2), ierr)
    t_end = MPI_Wtime()
    write(*, '(A, "Rank ", I0, ": ", I0, "^", I0, " = ", I0, " (in ", F0.6, " seconds)")') &
      "[Persistent]" // char(9), rank, buf_s, n_iter, ans, t_end - t_start
    call MPI_Finalize(ierr)
end program persistent_p2p