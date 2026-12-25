// round 34: a register that only an `initial` writes: Verilator reads its value everywhere, also before the `initial`,
// and at time 0 it changes too; the wrapper cannot do both
module ino(input clk, input d, output [3:0] id, output reg [7:0] q);
  reg [3:0] r;
  initial r = 4'd5;
  assign id = r;
  initial q = 0;
  always @(posedge clk) q <= {q[6:0], d};
endmodule
