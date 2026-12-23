module a9(input clk, input [1:0] a, input [1:0] b, input we, input [7:0] d, input [5:0] i, output reg z, output reg [3:0] y);
  reg [7:0] m [0:3];
  always @(posedge clk) begin if (we) m[a] <= d; z <= m[b][i]; y <= m[b][i -: 4]; end
endmodule
