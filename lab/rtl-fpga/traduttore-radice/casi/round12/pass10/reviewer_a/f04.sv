// tables counted from the end with a sub, wrapping positions, columns and rows by different processes
module f04(input clk, input [2:0] r, input [2:0] c, input [7:0] d, input [1:0] we, output reg [63:0] t, output [7:0] q, output [3:0] n, output reg [63:0] u, output reg [127:0] v);
  always @(posedge clk) if (we[0]) t[63 - {r, 3'b0} -: 8] <= d;
  genvar g; generate for (g = 0; g < 8; g = g + 1) begin : col always @(posedge clk) if (we[1]) u[(7 - r) * 8 + g] <= d[7 - g]; end endgenerate
  assign q = t[56 - 8 * r +: 8]; assign n = u[(r - 1) * 8 + 4 +: 4];
  always @(posedge clk) begin v[(8 - r) * 8 + 7 -: 8] <= d; v[64 + (7 - c) * 8 +: 4] <= d[3:0]; end
endmodule
