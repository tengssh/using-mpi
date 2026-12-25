.PHONY: clean
FC ?= mpif90
MPIRUN ?= mpirun
FLAG ?= -g -O3
NUM_PROCESS ?= 4
OMP_NUM_THREADS ?= 2

# Standard MPI
%.exe: %.f90
	$(FC) $(FLAG) -o $@ $< 
	$(MPIRUN) -np $(NUM_PROCESS) $@

# MPI + OpenMP
%_omp.exe: %_omp.f90
	$(FC) $(FLAG) -fopenmp -o $@ $< 
	OMP_NUM_THREADS=$(OMP_NUM_THREADS) $(MPIRUN) -np $(NUM_PROCESS) $@

clean:
	@rm -f *.exe