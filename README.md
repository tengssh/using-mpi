# Using MPI

Message-Passing Interface (MPI) libraries (such as [Open MPI](https://www.open-mpi.org/) and [MPICH](https://www.mpich.org/)) provide APIs for message passing between distributed-memory processes and are widely used for parallel and high-performance computing.

## Basic
1. Hello World ([C](./C/01-hello_world.c), [Fortran](./Fortran/01-hello_world.f90), [Python](./Python/01-hello_world.py))
2. Point-to-Point Communication: Synchronous Send/Receive ([C](./C/02-p2p_sync.c), [Fortran](./Fortran/02-p2p_sync.f90), [Python](./Python/02-p2p_sync.py))
3. Point-to-Point Communication: Asynchronous Send ([C](./C/03-p2p_async.c), [Fortran](./Fortran/03-p2p_async.f90), [Python](./Python/03-p2p_async.py))
4. Point-to-Point Communication: Standard Send/Probe/Recv ([C](./C/04-p2p_std.c), [Fortran](./Fortran/04-p2p_std.f90), [Python](./Python/04-p2p_std.py))
5. Non-blocking Communication: Ring ([C](./C/05-nonblock_ring.c), [Fortran](./Fortran/05-nonblock_ring.f90), [Python](./Python/05-nonblock_ring.py))
6. Collective Communication: Broadcast/Scatter/Gather/Scan ([C](./C/06-collective_bsg_scan.c), [Fortran](./Fortran/06-collective_bsg_scan.f90), [Python](./Python/06-collective_bsg_scan.py))
7. Collective Communication: Reduce ([C](./C/07-collective_reduce.c), [Fortran](./Fortran/07-collective_reduce.f90), [Python](./Python/07-collective_reduce.py))

## Advanced
8. MPI & Threads ([C](./C/08-threads_omp.c), [Fortran](./Fortran/08-threads_omp.f90), [Python](./Python/08-threads_omp.py))
9. Persistent Communication: Point-to-Point ([C](./C/09-persistent_p2p.c), [Fortran](./Fortran/09-persistent_p2p.f90), [Python](./Python/09-persistent_p2p.py))

## References
- Documentation
    - https://www.mpi-forum.org/
    - https://www.mpich.org/static/docs/latest/
    - https://wgropp.cs.illinois.edu/usingmpiweb/
    - https://rookiehpc.org/
    - https://mpi4py.readthedocs.io/
- Courses & Tutorials
    - https://github.com/EPCCed/archer2-MPI-2020-05-14/
    - https://indico3-jsc.fz-juelich.de/event/308/
    - https://www.youtube.com/playlist?list=PLxVedhmuwLq2Ie88ODuZufCGorawPO1AP
    - https://indico3-jsc.fz-juelich.de/event/337/
    - [Python Threading] https://realpython.com/intro-to-python-threading/
    - [Visualize MPI code execution] [MPI Tutor](https://mpi-tutor.netlify.app/)

## License

All the code in this repository is released under the [MIT License](./LICENSE).