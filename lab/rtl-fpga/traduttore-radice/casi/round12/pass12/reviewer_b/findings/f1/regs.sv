module regs(input clk, input [31:0] a, lim, input [4:0] n, input [1:0] k, input [7:0] w, output [31:0] x, output [39:0] y);
  wire [31:0] full = ~(a < lim);
  logic [31:0] r0, r1;
  always_ff @(posedge clk) r0 <= (full >> n) >> k;
  always_ff @(posedge clk) r1 <= (full >> n) >> k;
  assign x = r0;
  assign y = {r1, w};
endmodule
