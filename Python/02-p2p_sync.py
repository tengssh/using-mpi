from mpi4py import MPI

# MPI communicator
comm = MPI.COMM_WORLD

# Get rank and size
rank = comm.Get_rank()
size = comm.Get_size()

if size < 2:
    if rank == 0:
        print("Error: This program requires at least 2 processes.")
    comm.Abort()

# Send/Receive (synchronous)
if rank == 0:
    x_send0 = [1, 2, 3]
    comm.ssend(x_send0, dest=1, tag=0)
    print(f"Send array {x_send0} from rank {rank}")
elif rank == 1:
    status = MPI.Status()
    x_recv1 = comm.recv(source=0, tag=0, status=status)
    print(f"Received array {x_recv1} on rank {rank} from rank {status.Get_source()} with tag={status.Get_tag()}")
elif rank == 2:
    x_send2 = 101
    comm.ssend(x_send2, dest=3, tag=1)
    print(f"Send scalar {x_send2} from rank {rank}")
elif rank == 3:
    status = MPI.Status()
    x_recv3 = comm.recv(source=2, tag=1, status=status)
    print(f"Received scalar {x_recv3} on rank {rank} from rank {status.Get_source()} with tag={status.Get_tag()}")