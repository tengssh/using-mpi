.PHONY: clean
CC ?= mpicc
MPIRUN ?= mpirun
FLAG ?= -g -O3
NUM_PROCESS ?= 4
OMP_NUM_THREADS ?= 2

# Standard MPI
%.exe: %.c
	$(CC) $(FLAG) -o $@ $< 
	$(MPIRUN) -np $(NUM_PROCESS) $@

# MPI + OpenMP
%_omp.exe: %_omp.c
	$(CC) $(FLAG) -fopenmp -o $@ $< 
	OMP_NUM_THREADS=$(OMP_NUM_THREADS) $(MPIRUN) -np $(NUM_PROCESS) $@

clean:
	@rm -f *.exe