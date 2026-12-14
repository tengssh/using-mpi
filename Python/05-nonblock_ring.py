from mpi4py import MPI

comm = MPI.COMM_WORLD
rank = comm.Get_rank()
size = comm.Get_size()

# Ring topology
rank_up = (rank + 1) % size
rank_dn = (rank - 1 + size) % size

# Buffers
send_buf = rank + 100
recv_buf = -1

# Non-blocking send to the upper process
req_send = comm.isend(send_buf, dest=rank_up, tag=0)
print(f"Rank {rank}: Initiating send of {send_buf} to rank {rank_up}")

# Non-blocking receive from the lower process
req_recv = comm.irecv(source=rank_dn, tag=0)
print(f"Rank {rank}: Initiating receive from rank {rank_dn}")

# Waiting for non-blocking operations to complete
MPI.Request.Waitall([req_send, req_recv])
recv_buf = req_recv.wait()
print(f"Rank {rank}: Completed receive of {recv_buf} from rank {rank_dn}")

#req_send.Wait()
print(f"Rank {rank}: Completed send of {send_buf} to rank {rank_up}")