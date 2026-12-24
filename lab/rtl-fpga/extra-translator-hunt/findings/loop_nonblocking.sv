// Silent error 1. A loop that Verilator does not unroll, and a register that is read and
// written with <= inside it. Every turn must read the value from before the clock edge, and
// the model of Verilator reads the one of the turn before.
module loop_nonblocking(input logic clk, input logic [99:0] x, output logic [15:0] q);
  always_ff @(posedge clk)
    for (int i = 0; i < 100; i++)
      if (x[i]) q <= q + i;
endmodule
