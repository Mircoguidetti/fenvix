"""K0: the cocotb tests of PicoRV32. The top module is `picorv32`: the real chip or the hand-written shell of g0-u0, which
has the same name and the same ports. The test does not know which of the two it drives. Only the 6 outputs that the shell
reproduces are read. k0.py runs them, one per process; every test writes its numbers in the file K0_OUTCOME.
"""
import json
import os
import pickle
import time

import cocotb
from cocotb.clock import Clock
from cocotb.triggers import FallingEdge, ReadOnly, RisingEdge, Timer

from bench import EXPECTED, Bench, read_firmware

PERIOD = 10  # ns, as in tb_base.sv
CYCLES = EXPECTED['cycles']


def write_outcome(**values):
    with open(os.environ['K0_OUTCOME'], 'w') as f:
        json.dump(values, f)


def start(dut):
    """Inputs at rest and clock. The first rising edge comes after half a period, as in tb_base.sv."""
    for name in ('resetn', 'mem_ready', 'mem_rdata', 'pcpi_wr', 'pcpi_rd', 'pcpi_wait', 'pcpi_ready', 'irq'):
        getattr(dut, name).value = 0
    clock = Clock(dut.clk, PERIOD, unit='ns')
    # with COCOTB_TRUST_INERTIAL_WRITES=1 (the default with Verilator) the clock is in C++, with 0 it is in Python
    assert clock.impl == os.environ['K0_CLOCK'], f'clock {clock.impl}, expected {os.environ["K0_CLOCK"]}'
    clock.start(start_high=False)
    return clock


def read(dut, b, every):
    """The stable outputs of the cycle: (trap, mem_valid) and, if there is a new access, also address, data and bytes
    written."""
    u = (int(dut.trap.value), int(dut.mem_valid.value))
    if every or (u[1] and not b.ready):
        u += (int(dut.mem_addr.value), int(dut.mem_wdata.value), int(dut.mem_wstrb.value))
    return u


def respond(dut, b, u):
    """Gives the bench the outputs `u` of the cycle that ends and writes on the chip the inputs of the next cycle."""
    in_reset = not b.resetn
    if b.step(u[0], u[1]):
        b.access(*u[2:5])
        dut.mem_rdata.value = b.data
    if in_reset and b.resetn:
        dut.resetn.value = 1
    dut.mem_ready.value = int(b.ready)


def close(b, begin, clock, **more):
    seconds = time.perf_counter() - begin
    write_outcome(inside=seconds, clock=clock.impl, **b.outcome(), **more)
    errors = b.errors()
    assert not errors, 'K0 ERROR: ' + '; '.join(errors)


async def run(dut, trace=False, probe=None, record=None):
    """The cycle of an ordinary bench: right after the edge it writes the inputs, then with ReadOnly it reads the stable
    outputs.

    `probe` counts what is read on mem_valid when it changes, "early", right after the edge, or "late", after ReadOnly.
    """
    b = Bench(read_firmware(os.environ['K0_FIRMWARE']))
    counts = {'old': 0, 'new': 0}
    clock = start(dut)
    edge, stable = RisingEdge(dut.clk), ReadOnly()
    await stable
    u = read(dut, b, trace)
    begin = None
    while True:
        if trace:
            b.trace(u[0], u[1], int(dut.mem_instr.value), *u[2:5])
        await edge
        if begin is None:
            begin = time.perf_counter()
        if probe == 'early':
            seen = int(dut.mem_valid.value)
        if record is not None:
            record.append(u)
        respond(dut, b, u)
        if b.finished:
            break
        await stable
        if probe == 'late':
            seen = int(dut.mem_valid.value)
        before, u = u, read(dut, b, trace)
        if probe and u[1] != before[1]:
            counts['old' if seen == before[1] else 'new'] += 1
    return b, begin, clock, counts


@cocotb.test()
async def bench(dut):
    b, begin, clock, _ = await run(dut)
    close(b, begin, clock)


@cocotb.test()
async def bench_falling(dut):
    """One wake-up per cycle: at the falling edge it writes the answer to the outputs read at the one before, then reads."""
    b = Bench(read_firmware(os.environ['K0_FIRMWARE']))
    clock = start(dut)
    falling = FallingEdge(dut.clk)
    await ReadOnly()
    u = read(dut, b, False)
    await RisingEdge(dut.clk)
    begin = time.perf_counter()
    while True:
        await falling
        respond(dut, b, u)
        if b.finished:
            break
        u = read(dut, b, False)
    close(b, begin, clock)


@cocotb.test()
async def trace(dut):
    b, begin, clock, _ = await run(dut, trace=True)
    close(b, begin, clock, all_bits=f'{b.all_bits:016x}')


@cocotb.test()
async def probe(dut):
    b, begin, clock, counts = await run(dut, probe='early')
    close(b, begin, clock, **counts)


@cocotb.test()
async def probe_late(dut):
    b, begin, clock, counts = await run(dut, probe='late')
    close(b, begin, clock, **counts)


@cocotb.test()
async def record(dut):
    """Saves the outputs seen by the bench, to give them back to bench.py without a simulator (k0.py, "pure")."""
    outputs = []
    b, begin, clock, _ = await run(dut, record=outputs)
    with open(os.environ['K0_RECORDED'], 'wb') as f:
        pickle.dump(outputs, f)
    close(b, begin, clock)


async def sleep(dut, cycles):
    """cocotb only gives the clock, with the chip in reset, and the test sleeps until the end."""
    clock = start(dut)
    begin = time.perf_counter()
    await Timer(cycles * PERIOD, unit='ns')
    return clock, time.perf_counter() - begin


@cocotb.test()
async def clock_only(dut):
    clock, seconds = await sleep(dut, CYCLES)
    write_outcome(inside=seconds, clock=clock.impl, cycles=CYCLES)


@cocotb.test()
async def count_clock(dut):
    """clock_only with an edge counter next to it: proves that the cycles are the stated ones. It is not timed."""
    edges = 0

    async def count():
        nonlocal edges
        while True:
            await RisingEdge(dut.clk)
            edges += 1

    cocotb.start_soon(count())
    clock, seconds = await sleep(dut, CYCLES)
    write_outcome(inside=seconds, clock=clock.impl, edges=edges)
    assert edges == CYCLES, f'K0 ERROR: {edges} edges, expected {CYCLES}'


@cocotb.test()
async def empty(dut):
    clock, seconds = await sleep(dut, 10)
    write_outcome(inside=seconds, clock=clock.impl, cycles=10)
