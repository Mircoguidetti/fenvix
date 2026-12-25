// two copies of the same unit on the same inputs (a lockstep pair): Verilator keeps one calculation and copies it
module shifter(input [31:0] a, lim, input [4:0] n, input [1:0] k, output [31:0] mask);
  wire [31:0] full = ~(a < lim);
  assign mask = (full >> n) >> k;
endmodule
module lockstep(input clk, input [31:0] a, lim, input [4:0] n, input [1:0] k, output [31:0] m0, m1, output logic bad, output logic [31:0] q);
  shifter u0(.a, .lim, .n, .k, .mask(m0));
  shifter u1(.a, .lim, .n, .k, .mask(m1));
  always_ff @(posedge clk) begin q <= m1; bad <= m0 != m1; end
endmodule
