"""Lavori in processi separati, un processo per lavoro. Se un processo muore (memoria finita, KaHyPar che cade) si ferma tutto e si dice quale:
`multiprocessing.Pool` in quel caso aspetterebbe per sempre. Se muore il padre muoiono anche i figli: nessuno resta a scrivere file."""
import ctypes
import multiprocessing
import multiprocessing.connection
import os
import signal
import traceback

PR_SET_PDEATHSIG = 1                                          # linux/prctl.h
_libc = ctypes.CDLL(None, use_errno=True)


class ErroreProcesso(Exception):
    pass


def _figlio(fun, lavoro, tubo, padre):
    if _libc.prctl(PR_SET_PDEATHSIG, signal.SIGKILL, 0, 0, 0) or os.getppid() != padre:      # il padre può essere morto prima della prctl
        os._exit(1)
    try:
        r = (True, fun(lavoro))
    except BaseException:                                     # noqa: B902  (tutto torna al padre, che si ferma)
        r = (False, traceback.format_exc())
    tubo.send(r)
    tubo.close()


def in_processi(fun, lavori, quanti, nome=str):
    """genera (lavoro, risultato) man mano che finiscono, con al più `quanti` processi insieme. nome(lavoro): come chiamarlo in un errore."""
    ctx = multiprocessing.get_context('fork')
    da_fare, vivi = list(lavori)[::-1], {}
    try:
        while da_fare or vivi:
            while da_fare and len(vivi) < quanti:
                x = da_fare.pop()
                qui, la = ctx.Pipe(duplex=False)
                p = ctx.Process(target=_figlio, args=(fun, x, la, os.getpid()))
                p.start()
                la.close()                                    # così, se il figlio muore, da questa parte si vede la fine
                vivi[qui] = (p, x)
            for tubo in multiprocessing.connection.wait(list(vivi)):
                p, x = vivi.pop(tubo)
                try:
                    bene, r = tubo.recv()
                except (EOFError, OSError):                   # OSError: ucciso a metà del risultato
                    p.join()
                    raise ErroreProcesso(f'il processo di {nome(x)} è morto (codice {p.exitcode}): di solito è finita la memoria') from None
                tubo.close()
                p.join()
                if not bene:
                    raise ErroreProcesso(f'errore nel processo di {nome(x)}:\n{r}')
                yield x, r
    finally:
        for p, _x in vivi.values():
            p.terminate()
        for p, _x in vivi.values():
            p.join()
