module a3(input clk, input [2:0] i, input [0:31] v, input [3:0] d, output reg z, output reg [3:0] y, output reg [0:31] r);
  always @(posedge clk) begin z <= v[i-3]; y <= v[i-3 +: 4]; r[i-3] <= d[0]; end
endmodule
