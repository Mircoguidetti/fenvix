"""K0: i test cocotb di PicoRV32. Il modulo principale è `picorv32`: il chip vero o il guscio a mano di g0-u0, che ha lo
stesso nome e le stesse porte. Il test non sa quale dei due ha davanti. Si leggono solo le 6 uscite che il guscio
riproduce. Li lancia k0.py, uno per processo; ogni test scrive i suoi numeri nel file K0_ESITO.
"""
import json
import os
import pickle
import time

import cocotb
from cocotb.clock import Clock
from cocotb.triggers import FallingEdge, ReadOnly, RisingEdge, Timer

from banco import ATTESO, Banco, leggi_firmware

PERIODO = 10  # ns, come tb_base.sv
CICLI = ATTESO['cicli']


def scrivi_esito(**valori):
    with open(os.environ['K0_ESITO'], 'w') as f:
        json.dump(valori, f)


def avvia(dut):
    """Ingressi a riposo e clock. Il primo fronte di salita è dopo mezzo periodo, come in tb_base.sv."""
    for nome in ('resetn', 'mem_ready', 'mem_rdata', 'pcpi_wr', 'pcpi_rd', 'pcpi_wait', 'pcpi_ready', 'irq'):
        getattr(dut, nome).value = 0
    clock = Clock(dut.clk, PERIODO, unit='ns')
    # con COCOTB_TRUST_INERTIAL_WRITES=1 (di serie con Verilator) il clock è in C++, con 0 è in Python
    assert clock.impl == os.environ['K0_CLOCK'], f'clock {clock.impl}, atteso {os.environ["K0_CLOCK"]}'
    clock.start(start_high=False)
    return clock


def leggi(dut, b, tutte):
    """Le uscite ferme del ciclo: (trap, mem_valid) e, se c'è un accesso nuovo, anche indirizzo, dati e byte scritti."""
    u = (int(dut.trap.value), int(dut.mem_valid.value))
    if tutte or (u[1] and not b.pronto):
        u += (int(dut.mem_addr.value), int(dut.mem_wdata.value), int(dut.mem_wstrb.value))
    return u


def rispondi(dut, b, u):
    """Dà al banco le uscite `u` del ciclo che finisce e scrive sul chip gli ingressi del ciclo dopo."""
    in_reset = not b.resetn
    if b.passo(u[0], u[1]):
        b.accesso(*u[2:5])
        dut.mem_rdata.value = b.dato
    if in_reset and b.resetn:
        dut.resetn.value = 1
    dut.mem_ready.value = int(b.pronto)


def chiudi(b, inizio, clock, **altro):
    secondi = time.perf_counter() - inizio
    scrivi_esito(interno=secondi, clock=clock.impl, **b.esito(), **altro)
    errori = b.errori()
    assert not errori, 'K0 ERRORE: ' + '; '.join(errori)


async def corri(dut, traccia=False, sonda=None, registra=None):
    """Il ciclo di un banco normale: subito dopo il fronte scrive gli ingressi, poi con ReadOnly legge le uscite ferme.

    `sonda` conta che cosa si legge su mem_valid quando cambia, "subito" dopo il fronte o "tardi", dopo ReadOnly.
    """
    b = Banco(leggi_firmware(os.environ['K0_FIRMWARE']))
    conta = {'vecchi': 0, 'nuovi': 0}
    clock = avvia(dut)
    fronte, fermo = RisingEdge(dut.clk), ReadOnly()
    await fermo
    u = leggi(dut, b, traccia)
    inizio = None
    while True:
        if traccia:
            b.traccia(u[0], u[1], int(dut.mem_instr.value), *u[2:5])
        await fronte
        if inizio is None:
            inizio = time.perf_counter()
        if sonda == 'subito':
            letto = int(dut.mem_valid.value)
        if registra is not None:
            registra.append(u)
        rispondi(dut, b, u)
        if b.finito:
            break
        await fermo
        if sonda == 'tardi':
            letto = int(dut.mem_valid.value)
        prima, u = u, leggi(dut, b, traccia)
        if sonda and u[1] != prima[1]:
            conta['vecchi' if letto == prima[1] else 'nuovi'] += 1
    return b, inizio, clock, conta


@cocotb.test()
async def banco(dut):
    b, inizio, clock, _ = await corri(dut)
    chiudi(b, inizio, clock)


@cocotb.test()
async def banco_discesa(dut):
    """Un risveglio per ciclo: alla discesa scrive la risposta alle uscite lette alla discesa prima, poi legge."""
    b = Banco(leggi_firmware(os.environ['K0_FIRMWARE']))
    clock = avvia(dut)
    discesa = FallingEdge(dut.clk)
    await ReadOnly()
    u = leggi(dut, b, False)
    await RisingEdge(dut.clk)
    inizio = time.perf_counter()
    while True:
        await discesa
        rispondi(dut, b, u)
        if b.finito:
            break
        u = leggi(dut, b, False)
    chiudi(b, inizio, clock)


@cocotb.test()
async def traccia(dut):
    b, inizio, clock, _ = await corri(dut, traccia=True)
    chiudi(b, inizio, clock, tutto=f'{b.tutto:016x}')


@cocotb.test()
async def sonda(dut):
    b, inizio, clock, conta = await corri(dut, sonda='subito')
    chiudi(b, inizio, clock, **conta)


@cocotb.test()
async def sonda_tardi(dut):
    b, inizio, clock, conta = await corri(dut, sonda='tardi')
    chiudi(b, inizio, clock, **conta)


@cocotb.test()
async def registra(dut):
    """Salva le uscite viste dal banco, per ridarle a banco.py senza simulatore (k0.py, "puro")."""
    uscite = []
    b, inizio, clock, _ = await corri(dut, registra=uscite)
    with open(os.environ['K0_REGISTRATE'], 'wb') as f:
        pickle.dump(uscite, f)
    chiudi(b, inizio, clock)


async def dormi(dut, cicli):
    """cocotb dà solo il clock, con il chip in reset, e il test dorme fino alla fine."""
    clock = avvia(dut)
    inizio = time.perf_counter()
    await Timer(cicli * PERIODO, unit='ns')
    return clock, time.perf_counter() - inizio


@cocotb.test()
async def solo_clock(dut):
    clock, secondi = await dormi(dut, CICLI)
    scrivi_esito(interno=secondi, clock=clock.impl, cicli=CICLI)


@cocotb.test()
async def conta_clock(dut):
    """solo_clock con un contatore di fronti accanto: prova che i cicli sono quelli detti. Non si cronometra."""
    fronti = 0

    async def conta():
        nonlocal fronti
        while True:
            await RisingEdge(dut.clk)
            fronti += 1

    cocotb.start_soon(conta())
    clock, secondi = await dormi(dut, CICLI)
    scrivi_esito(interno=secondi, clock=clock.impl, fronti=fronti)
    assert fronti == CICLI, f'K0 ERRORE: {fronti} fronti, attesi {CICLI}'


@cocotb.test()
async def vuoto(dut):
    clock, secondi = await dormi(dut, 10)
    scrivi_esito(interno=secondi, clock=clock.impl, cicli=10)
