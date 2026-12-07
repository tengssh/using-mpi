MPIRUN ?= mpirun
NUM_PROCESS ?= 4

.PHONY: %.exe
%.exe: %.py
	$(MPIRUN) -np $(NUM_PROCESS) python3 $<