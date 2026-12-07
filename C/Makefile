.PHONY: clean
CC ?= mpicc
MPIRUN ?= mpirun
FLAG ?= -g -O3
NUM_PROCESS ?= 4

%.exe: %.c
	$(CC) $(FLAG) -o $@ $< 
	$(MPIRUN) -np $(NUM_PROCESS) $@

clean:
	@rm -f *.exe