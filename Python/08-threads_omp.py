import os
import threading
from concurrent.futures import ThreadPoolExecutor, as_completed
from mpi4py import MPI
import numpy as np

class Worker(threading.Thread):
    def __init__(
        self,
        tid: int,
        nthreads: int,
        comm: MPI.Comm,
        rank: int,
        rank_up: int,
        rank_dn: int,
        provided: int,
    ) -> None:
        super().__init__(name=f"({rank}, {tid})")
        self.tid = tid
        self.nthreads = nthreads
        self.comm = comm
        self.rank = rank
        self.rank_up = rank_up
        self.rank_dn = rank_dn
        self.provided = provided

    def run(self) -> None:
        tag = self.tid
        send_buf = np.array([self.rank * 100 + self.tid], dtype=np.int32)
        recv_buf = np.array([-1], dtype=np.int32)

        print(f"(Rank, Thread ID): ({self.rank}, {self.tid}) "
              f"({self.nthreads} total threads)", end=" ")
        if MPI.Is_thread_main():
            print("is MPI main thread")
        else:
            print("is not MPI main thread")

        if self.provided == MPI.THREAD_MULTIPLE:
            #req = comm.Isend([send_buf, MPI.INT], dest=rank_up, tag=tag)
            self.comm.Send([send_buf, MPI.INT], dest=self.rank_up, tag=tag)
            print(
                f"(Rank, Thread ID): ({self.rank}, {self.tid}) | Send: {send_buf[0]} "
                f"to (Rank, Tag): ({self.rank_up}, {tag})"
            )

            status = MPI.Status()
            msg = MPI.Message.Probe(self.comm, source=self.rank_dn, tag=tag, status=status)
            msg.Recv([recv_buf, MPI.INT], status=status)
            #req.Wait()
            print(
                f"(Rank, Thread ID): ({self.rank}, {self.tid}) | Recv: {recv_buf[0]} "
                f"from (Rank, Tag): ({status.Get_source()}, {status.Get_tag()})"
            )

def main() -> None:
    comm = MPI.COMM_WORLD
    rank = comm.Get_rank()
    size = comm.Get_size()

    provided = MPI.Query_thread()
    if rank == 0:
        print(f"MPI Thread support level: {provided}", flush=True)

    # Ring Topology
    rank_up = (rank + 1) % size
    rank_dn = (rank - 1 + size) % size
    nthreads = int(os.environ.get("OMP_NUM_THREADS", "2"))

    main_worker = Worker(
        tid=0,
        nthreads=nthreads,
        comm=comm,
        rank=rank,
        rank_up=rank_up,
        rank_dn=rank_dn,
        provided=provided,
    )

    if nthreads == 1:
        main_worker.run()
    else:
        other_workers = [
            Worker(
                tid=tid,
                nthreads=nthreads,
                comm=comm,
                rank=rank,
                rank_up=rank_up,
                rank_dn=rank_dn,
                provided=provided,
            )
            for tid in range(1, nthreads)
        ]

        # equivalent to worker.start() + worker.join()
        with ThreadPoolExecutor(max_workers=nthreads - 1) as executor:
            others = [executor.submit(w.run) for w in other_workers]
            main_worker.run()
            for o in as_completed(others):
                o.result()

if __name__ == "__main__":
    main()