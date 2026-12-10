from mpi4py import MPI
import pickle

# MPI communicator
comm = MPI.COMM_WORLD

# Get rank and size
rank = comm.Get_rank()
size = comm.Get_size()

if size != 4:
    print("This program is meant to be run with 4 processes.")
    MPI.Finalize()
    exit(0)

# Send/Receive (asynchronous)
if rank == 0:
    x_send0 = [1, 2, 3]
    # Attach buffer
    buf_size = len(pickle.dumps(x_send0)) + MPI.BSEND_OVERHEAD
    MPI.Attach_buffer(bytearray(buf_size))
    print(f"Attach buffer size of ({MPI.BSEND_OVERHEAD} + {len(pickle.dumps(x_send0))} = {buf_size}) bytes on rank {rank}")
    # Buffered send
    comm.bsend(x_send0, dest=1, tag=0)
    print(f"Send array {x_send0} from rank {rank}")
    # Detach buffer
    MPI.Detach_buffer()
    print(f"Detach & free buffer on rank {rank}")
elif rank == 1:
    status = MPI.Status()
    x_recv1 = comm.recv(source=MPI.ANY_SOURCE, tag=MPI.ANY_TAG, status=status)
    print(f"Received array {x_recv1} on rank {rank} from rank {status.Get_source()} with tag={status.Get_tag()}")
elif rank == 2:
    x_send2 = 101
    # Attach buffer
    buf_size = len(pickle.dumps(x_send2)) + MPI.BSEND_OVERHEAD
    MPI.Attach_buffer(bytearray(buf_size))
    print(f"Attach buffer size of ({MPI.BSEND_OVERHEAD} + {len(pickle.dumps(x_send2))} = {buf_size}) bytes on rank {rank}")
    # Buffered send
    comm.bsend(x_send2, dest=3, tag=1)
    print(f"Send scalar {x_send2} from rank {rank}")
    # Detach buffer
    MPI.Detach_buffer()
    print(f"Detach & free buffer on rank {rank}")
elif rank == 3:
    status = MPI.Status()
    x_recv3 = comm.recv(source=MPI.ANY_SOURCE, tag=MPI.ANY_TAG, status=status)
    print(f"Received scalar {x_recv3} on rank {rank} from rank {status.Get_source()} with tag={status.Get_tag()}")