"""Runs every chunk of the tests and writes the whole text of each one, in order and without times: run_tests.py prints only the first to finish.

  python3 all_pieces.py lab/rtl-fpga/runtime-host/prove prove lavori esegui before.txt 4       # commit 86e3ac6a, in Italian
  python3 all_pieces.py lab/rtl-fpga/runtime-host/tests run_tests jobs execute after.txt 4

Arguments: folder, module, function that lists the chunks, function that runs one, output file, processes. For the AddressSanitizer library set
FNXRT_LIB, LD_PRELOAD, PYTHONMALLOC and ASAN_OPTIONS=detect_leaks=0 as run_tests.py --asan does."""
import concurrent.futures as cf
import sys

SEEDS = 4000
FOLDER, MODULE, LIST, RUN, OUT, PROCESSES = sys.argv[1:7]
sys.path.insert(0, FOLDER)


def one(i):
    m = __import__(MODULE)
    name, f, args = getattr(m, LIST)(SEEDS)[i]
    return name, args, getattr(m, RUN)(f, args)


if __name__ == '__main__':
    n = len(getattr(__import__(MODULE), LIST)(SEEDS))
    with cf.ProcessPoolExecutor(int(PROCESSES)) as e, open(OUT, 'w', encoding='utf-8') as o:
        for r in e.map(one, range(n)):
            print(*r, file=o)
