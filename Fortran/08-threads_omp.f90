program threads_omp
    use mpi_f08
    use omp_lib
    implicit none

    integer :: rank, size, rank_up, rank_dn, tag
    integer :: tid, ierr, provided
    integer :: send_buf, recv_buf
    logical :: flag
    type(MPI_Comm) :: comm
    type(MPI_Message) :: msg
    type(MPI_Status) :: status
    
    ! Initialize MPI + OpenMP
    call MPI_Init_thread(MPI_THREAD_MULTIPLE, provided, ierr)
    comm = MPI_COMM_WORLD
    call MPI_Comm_rank(comm, rank, ierr)
    call MPI_Comm_size(comm, size, ierr)
    
    if (rank==0) then
        call MPI_Query_thread(provided, ierr)
        ! 0: MPI_THREAD_SINGLE
        ! 1: MPI_THREAD_FUNNELED
        ! 2: MPI_THREAD_SERIALIZED
        ! 3: MPI_THREAD_MULTIPLE
        write(*, '(a,i0)') 'MPI thread support level: ', provided
    end if

    ! Ring Topology 
    rank_up = mod(rank + 1, size)
    rank_dn = mod(rank - 1 + size, size)

    !$omp parallel private(tid, send_buf, recv_buf, flag, msg, status, ierr)
        tid = omp_get_thread_num()
        send_buf = rank * 100 + tid
        recv_buf = -1
        tag = tid

        call MPI_Is_thread_main(flag, ierr)
        if (flag) then
        write(*, '(a,i0,a,i0,a,i0,a)') &
            '(Rank, Thread ID): (', rank, ', ', tid, ') (', &
            omp_get_num_threads(), ' total threads) is MPI main thread'
        else
        write(*, '(a,i0,a,i0,a,i0,a)') &
            '(Rank, Thread ID): (', rank, ', ', tid, ') (', &
            omp_get_num_threads(), ' total threads) is not MPI main thread'
        end if

        if (provided == MPI_THREAD_MULTIPLE) then
            ! Matched probe and receive
            call MPI_Send(send_buf, 1, MPI_INTEGER, rank_up, tag, comm, ierr)
            write(*, '(a,i0,a,i0,a,i0,a,i0,a,i0,a)') &
                '(Rank, Thread ID): (', rank, ', ', tid, ') | Send: ', send_buf, &
                ' to (Rank, Tag): (', rank_up, ', ', tag, ')'
            call MPI_Mprobe(rank_dn, tag, comm, msg, status, ierr)
            call MPI_Mrecv(recv_buf, 1, MPI_INTEGER, msg, status, ierr)
            write(*, '(a,i0,a,i0,a,i0,a,i0,a,i0,a)') &
                '(Rank, Thread ID): (', rank, ', ', tid, ') | Recv: ', recv_buf, &
                ' from (Rank, Tag): (', status%MPI_SOURCE, ', ', status%MPI_TAG, ')'
        end if
    !$omp end parallel

    call MPI_Finalize(ierr)
end program threads_omp