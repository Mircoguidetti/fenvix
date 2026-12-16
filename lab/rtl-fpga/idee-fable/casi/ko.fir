FIRRTL version 4.0.0
circuit Top :
  module Fermo :
    input clock : Clock
    input reset : UInt<1>
    input i : UInt<8>
    output o : UInt<1>
    output p : UInt<1>
    regreset c : UInt<8>, clock, reset, UInt<8>(0)
    connect c, add(c, and(i, UInt<8>(1)))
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
    connect m.rd.addr, UInt<2>(1)
    connect m.wr.clk, clock
    connect m.wr.en, UInt<1>(1)
    connect m.wr.addr, UInt<2>(1)
    connect m.wr.data, c
    connect m.wr.mask, UInt<1>(1)
    connect o, or(geq(c, UInt<8>(200)), geq(m.rd.data, UInt<8>(200)))
    connect p, reset
  module Vivo :
    input clock : Clock
    input reset : UInt<1>
    input i : UInt<8>
    output o : UInt<8>
    regreset r : UInt<8>, clock, reset, UInt<8>(0)
    connect r, add(r, i)
    connect o, r
  public module Top :
    input clock : Clock
    input reset : UInt<1>
    output o : UInt<8>
    output q : UInt<1>
    output z : UInt<1>
    inst f of Fermo
    inst v of Vivo
    connect f.clock, clock
    connect f.reset, reset
    connect v.clock, clock
    connect v.reset, reset
    regreset s : UInt<8>, clock, reset, UInt<8>(3)
    connect s, xor(s, UInt<8>(1))
    connect f.i, s
    connect v.i, s
    connect o, v.o
    connect z, f.o
    connect q, f.p
