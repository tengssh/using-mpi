from mpi4py import MPI
import numpy as np

comm = MPI.COMM_WORLD
rank = comm.Get_rank()
size = comm.Get_size()

# Ring topology
rank_left = (rank - 1 + size) % size
rank_right = (rank + 1) % size

# Product init -> ans = buf_s ** n_iter
n_iter = 15
buf_s = np.array([2], dtype=np.int32)
buf_r = np.array([-1], dtype=np.int32)

# Standard Send/Recv
ans = np.int64(1)
t_start = MPI.Wtime()
for _ in range(n_iter):
    comm.Sendrecv(
        [buf_s, MPI.INT], dest=rank_left, sendtag=0,
        recvbuf=[buf_r, MPI.INT], source=rank_right, recvtag=0,
    )
    ans *= np.int64(buf_r[0])
t_end = MPI.Wtime()
print(f"[Standard]\tRank {rank}: {buf_s[0]}^{n_iter} = {ans} (in {t_end - t_start:.6f} seconds)")

# Persistent Send/Recv
ans = np.int64(1)
buf_r[0] = -1
t_start = MPI.Wtime()
req_send = comm.Send_init([buf_s, MPI.INT], dest=rank_left, tag=1)
req_recv = comm.Recv_init([buf_r, MPI.INT], source=rank_right, tag=1)
reqs = [req_send, req_recv]
for i in range(n_iter):
    req_send.Start()
    req_recv.Start()
    MPI.Request.Waitall(reqs)
    ans *= np.int64(buf_r[0])
req_send.Free()
req_recv.Free()
t_end = MPI.Wtime()
print(f"[Persistent]\tRank {rank}: {buf_s[0]}^{n_iter} = {ans} (in {t_end - t_start:.6f} seconds)")