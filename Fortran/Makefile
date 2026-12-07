.PHONY: clean
CC ?= mpif90
MPIRUN ?= mpirun
FLAG ?= -g -O3
NUM_PROCESS ?= 4

%.exe: %.f90
	$(CC) $(FLAG) -o $@ $< 
	$(MPIRUN) -np $(NUM_PROCESS) $@

clean:
	@rm -f *.exe