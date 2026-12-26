module t(input clk, input [1:0] s, output reg [7:0] q, output [31:0] n);
  parameter D0 = 4, D1 = 16, D2 = 64, D3 = 128;
  localparam DEPTHS = {D3, D2, D1, D0};
  always @(posedge clk) q <= DEPTHS[32*s +: 32];
  assign n = $bits(DEPTHS);
endmodule
