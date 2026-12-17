from mpi4py import MPI

comm = MPI.COMM_WORLD
rank = comm.Get_rank()
size = comm.Get_size()

root = 0

# Collective communication: Broadcast
count = size
buf = [0] * count

if (rank == root):
    print("Rank %d (root): " % rank, end="")
    for i in range(count):
        buf[i] = i
        print(buf[i], end=" ")
    print()

buf = comm.bcast(buf, root=root)

if (rank != root):
    print("Rank %d (after Broadcast): " % rank, end="")
    for i in range(count):
        print(buf[i], end=" ")
    print()

# Collective communication: Scatter
scatter_buf = comm.scatter(buf, root=root)
print("Rank %d (after Scatter): %d " % (rank, scatter_buf))

# Collective communication: Gather
sendbuf = rank + 1
gather_buf = comm.gather(sendbuf, root=root)
if (rank == root):
    print("Rank %d (after Gather): " % rank, end="")
    for i in range(count):
        print(gather_buf[i], end=" ")
    print()

# Collective communication: Scan
scan_buf = comm.scan(sendbuf, op=MPI.SUM)
print("Rank %d (after Scan, partial sum): %d " % (rank, scan_buf))