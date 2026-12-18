FIRRTL version 4.0.0
circuit Cg2 :
  public module Cg2 :
    input clock : Clock
    input clock2 : Clock
    input en : UInt<1>
    input te : UInt<1>
    input en2 : UInt<1>
    input x : UInt<8>
    output y : UInt<8>
    output z : UInt<8>
    output w : UInt<8>
    output v : UInt<8>
    reg c : UInt<4>, clock
    connect c, tail(add(c, UInt<4>(1)), 1)
    node g = intrinsic(circt_clock_gate : Clock, clock, en, te)
    node gc = intrinsic(circt_clock_gate : Clock, clock, bits(c, 0, 0))
    node g2 = intrinsic(circt_clock_gate : Clock, clock2, en2)
    reg r : UInt<8>, g
    reg s : UInt<8>, gc
    reg q : UInt<8>, g2
    connect r, tail(add(r, x), 1)
    connect s, xor(s, x)
    connect q, xor(r, s)
    mem m :
      data-type => UInt<8>
      depth => 4
      read-latency => 0
      write-latency => 1
      reader => r0
      writer => w0
      read-under-write => undefined
    connect m.r0.addr, bits(x, 1, 0)
    connect m.r0.en, UInt<1>(1)
    connect m.r0.clk, clock
    connect m.w0.addr, bits(x, 3, 2)
    connect m.w0.en, UInt<1>(1)
    connect m.w0.clk, gc
    connect m.w0.data, q
    connect m.w0.mask, UInt<1>(1)
    connect y, r
    connect z, s
    connect w, q
    connect v, m.r0.data
