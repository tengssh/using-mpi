from mpi4py import MPI

comm = MPI.COMM_WORLD
rank = comm.Get_rank()
size = comm.Get_size()

# Standard Send/Probe/Recv
if rank % 2 == 0 and rank + 1 < size:
    x = 101
    comm.send(x, dest=rank + 1, tag=0)
    print(f"Rank {rank}: Sending value {x} to rank {rank + 1} with tag 0")
    status = MPI.Status()
    comm.Probe(source=MPI.ANY_SOURCE, tag=MPI.ANY_TAG, status=status)
    print(f"Rank {rank}: Probing message from source {status.Get_source()} with tag {status.Get_tag()}")
    y = comm.recv(source=status.Get_source(), tag=MPI.ANY_TAG, status=status)
    print(f"Rank {rank}: Received message from source {status.Get_source()} with value {y} and tag {status.Get_tag()}")
elif rank % 2 == 1 and rank - 1 >= 0:
    status = MPI.Status()
    comm.Probe(source=MPI.ANY_SOURCE, tag=MPI.ANY_TAG, status=status)
    print(f"Rank {rank}: Probing message from source {status.Get_source()} with tag {status.Get_tag()}")
    y = comm.recv(source=status.Get_source(), tag=MPI.ANY_TAG, status=status)
    print(f"Rank {rank}: Received message from source {status.Get_source()} with value {y} and tag {status.Get_tag()}")
    x = 42
    comm.send(x, dest=rank - 1, tag=0)
    print(f"Rank {rank}: Sending value {x} to rank {rank - 1} with tag 0")