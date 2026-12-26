#!/usr/bin/env python3
"""What the host program of today says of a program with the lane (isa 5): which of its two halves refuses it, with which text.

    lane_host.py BUILD        BUILD: a copy of host-v4/build/tests.so (make build/tests.so in a copy of host-v4 with its neighbours)

The program is one of corsia-v4/genera_v5.py; the port is that of the loader tests (tests/recorder.c), so nothing is simulated."""
import ctypes as C
import os
import sys
import tempfile

HERE = os.path.dirname(os.path.abspath(__file__))
LAB = os.path.normpath(os.path.join(HERE, '..', '..'))
os.environ['FNXRT_LIB'] = os.path.abspath(sys.argv[1])
sys.dont_write_bytecode = True
sys.path[:0] = [os.path.join(LAB, 'corsia-v4'), os.path.join(LAB, 'host-v4', 'tests'), os.path.join(LAB, 'runtime-host', 'tests')]
import genera_v5  # noqa: E402
import modello_v5  # noqa: E402
import loader as T  # noqa: E402  (the port and the names of the library)

lib, L = T.lib, T.L


def refusal(name, fpgas):
    port, seen, v, b = T.Port(), T.Recorder(), C.c_void_p(), lib.Backend()
    L.recorder_port(C.byref(seen), fpgas, C.byref(port))
    assert L.fnx_v4_open(C.byref(v), C.byref(port), None) == 0
    L.fnx_v4_backend(v, C.byref(b))
    try:
        lib.Rt(name, b)
        return 'accepted'
    except lib.LibError as e:
        return f'refused, code {e}'
    finally:
        L.fnx_v4_close(v)
        L.recorder_free(C.byref(seen))


circuit = genera_v5.Circuito(1)
doc, (words, data) = genera_v5.compila(circuit, 1)
with tempfile.TemporaryDirectory() as d:
    name = os.path.join(d, 'p')
    modello_v5.scrivi_file(name, doc, words, data)
    print('files', sorted(os.listdir(d)), 'isa', doc['isa'], 'FPGAs', doc['F'], 'with a lane on', len(doc['corsie']))
    print('host program of today:', refusal(name, doc['F']))
