FIRRTL version 4.0.0
circuit arst :
  module AsyncResetRegVec_w8 :
    input clock : Clock
    input reset : AsyncReset
    input io_d : UInt<8>
    output io_q : UInt<8>
    regreset reg : UInt<8>, clock, reset, UInt<8>(0h0)
    connect reg, io_d
    connect io_q, reg
  public module arst :
    input clock : Clock
    input reset : UInt<1>
    input d : UInt<8>
    output q : UInt<8>
    inst u of AsyncResetRegVec_w8
    connect u.clock, clock
    connect u.reset, asAsyncReset(reset)
    connect u.io_d, d
    connect q, u.io_q
