FIRRTL version 4.0.0
circuit Top :
  module Leaf :
    input clock : Clock
    input reset : UInt<1>
    input i : UInt<8>
    output o : UInt<8>
    output c : Clock
    output z : UInt<8>
    mem m :
      data-type => UInt<8>
      depth => 4
      read-latency => 0
      write-latency => 1
      reader => rd
      writer => wr
      read-under-write => undefined
    connect m.rd.clk, clock
    connect m.rd.en, UInt<1>(1)
    connect m.rd.addr, bits(i, 1, 0)
    connect m.wr.clk, clock
    connect m.wr.en, bits(i, 7, 7)
    connect m.wr.addr, bits(i, 3, 2)
    connect m.wr.data, i
    connect m.wr.mask, UInt<1>(1)
    connect z, m.rd.data
    regreset r : UInt<8>, clock, reset, UInt<8>(0)
    connect r, add(r, i)
    connect o, xor(r, UInt<8>(5))
    connect c, clock
  module Mid :
    input clock : Clock
    input reset : UInt<1>
    input i : UInt<8>
    output o : UInt<8>
    output u : UInt<8>
    inst l of Leaf
    connect l.clock, clock
    connect l.reset, reset
    connect l.i, and(i, UInt<8>(15))
    reg q : UInt<8>, l.c
    connect q, l.o
    connect o, q
    connect u, l.z
  public module Top :
    input clock : Clock
    input reset : UInt<1>
    input i : UInt<8>
    output o : UInt<8>
    inst a of Mid
    inst b of Mid
    connect a.clock, clock
    connect a.reset, reset
    connect b.clock, clock
    connect b.reset, reset
    connect a.i, i
    connect b.i, a.o
    connect o, xor(b.o, a.u)
