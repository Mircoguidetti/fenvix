`define N(x) x``_r
`define S(x) `"x`"
`define INI(r,v) reg [3:0] r = v;
module q(input clk, input we, input [3:0] a, output reg [3:0] o);
  `INI(`N(h),4'd6) `INI(`N(k),4'd3)
  localparam [31:0] P = `S(abcd);
  always @(posedge clk) begin if (we) h_r <= 4'd6; if (we) k_r <= 4'd3; o <= h_r ^ k_r ^ a ^ P[3:0]; end
endmodule
