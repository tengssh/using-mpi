from mpi4py import MPI
import numpy as np

# Custom reduction operation
def custom_sum(invec, inoutvec, datatype):
    if (datatype is not None):
        if (datatype.Get_name() != "MPI_INT"):
            print("Datatype must be MPI_INT!")
            return
    for i in range(len(invec)):
        inoutvec[i] += invec[i]
    return inoutvec

comm = MPI.COMM_WORLD
rank = comm.Get_rank()
size = comm.Get_size()

root = 0

# Register a custom operation
op = MPI.Op.Create(custom_sum, commute=True)

# Collective communicaiton: Reduce
count = 10
sendbuf = [1, 2, 3, 4, 5, 6, 7, 8, 9, 10]
recvbuf = [0] * count
sendbuf = np.array(sendbuf, dtype=np.int32)
recvbuf = np.array(recvbuf, dtype=np.int32)

if (rank == 0):
    print("Rank %d: Sendbuf" % rank)
    print(" ".join(map(str, sendbuf)))

#recvbuf = comm.reduce(sendbuf, op=op, root=root)
comm.Reduce(sendbuf, recvbuf, op=op, root=root) # used with numpy

if (rank == 0):
    print("Rank %d: Recvbuf" % rank)
    print(" ".join(map(str, recvbuf)))

op.Free()