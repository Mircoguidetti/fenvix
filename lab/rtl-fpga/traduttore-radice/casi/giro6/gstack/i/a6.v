module a6(input clk, input [5:0] i, input [31:0] v, input [7:0] d, output reg [3:0] y, output reg [31:0] r, output reg [31:0] s);
  always @(posedge clk) begin y <= v[i -: 4]; r[i -: 4] <= d[3:0]; s[i +: 8] <= d; end
endmodule
