FIRRTL version 4.0.0
circuit firtool :
  ; `small` and `time` are keywords of SystemVerilog: firtool writes small_0 and time_0, and the ones that had already these names
  ; become small_0_0 and time_0_0. The registers behind an address of 32 bits are all different, and random inputs do not find them
  module cfg :
    input clock : Clock
    input reset : UInt<1>
    input en : UInt<1>
    input d : UInt<8>
    output o : UInt<8>
    regreset c : UInt<8>, clock, reset, UInt<8>(0h0)
    when en :
      connect c, d
    connect o, c
  public module firtool :
    input clock : Clock
    input reset : UInt<1>
    input addr : UInt<32>
    input d : UInt<8>
    output q : UInt<8>
    output p : UInt<8>
    inst small of cfg
    inst small_0 of cfg
    connect small.clock, clock
    connect small.reset, reset
    connect small.d, d
    connect small.en, eq(addr, UInt<32>(0h40001234))
    connect small_0.clock, clock
    connect small_0.reset, reset
    connect small_0.d, not(d)
    connect small_0.en, eq(addr, UInt<32>(0h40005678))
    regreset n : UInt<8>, clock, reset, UInt<8>(0h0)
    connect n, tail(add(n, UInt<8>(0h1)), 1)
    connect q, xor(n, small.o)
    regreset time : UInt<8>, clock, reset, UInt<8>(0h5)
    connect time, xor(time, d)
    regreset time_0 : UInt<8>, clock, reset, UInt<8>(0h9)
    connect time_0, tail(add(time_0, time), 1)
    cmem reg : UInt<8>[8]
    infer mport w = reg[bits(d, 2, 0)], clock
    connect w, n
    infer mport r = reg[bits(addr, 2, 0)], clock
    connect p, xor(tail(add(small_0.o, time_0), 1), r)
