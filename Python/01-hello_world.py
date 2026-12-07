from mpi4py import MPI

# MPI communicator
comm = MPI.COMM_WORLD

# Get rank and size of the communicator
rank = comm.Get_rank()
size = comm.Get_size()

# Get processor name
procname = MPI.Get_processor_name()

print(f"Hello World from process {rank} of {size} on machine {procname}")