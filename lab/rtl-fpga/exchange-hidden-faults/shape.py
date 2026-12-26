"""The shape of the circuit of the drills: the smallest torus where two messages can meet on a link (3 x 3), DT = 2 as in the CL, and one core without memory.
Whoever changes it (small-cl) must look at `needs` of each drill (drills.py)."""
import board

CONF = dict(NX=3, NY=3, L=4, DP=2, DT=2)
W, NO_MEMORY = 64, 1 << 8
LIM = dict(board.C4.LIMITI, DT=CONF['DT'], SENZA_MEM=NO_MEMORY)


def build(fault, crossing=False):
    board.library(CONF, W, LIM, fault, crossing)
    return fault
