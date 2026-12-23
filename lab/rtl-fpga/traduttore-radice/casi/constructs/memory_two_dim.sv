module memory_two_dim(input clk, input rst, input a, input b, input [3:0] c, input [7:0] d, input signed [7:0] e, input [1:0] i, output reg [15:0] q);
  reg [3:0] m [0:1][0:3]; always @(posedge clk) begin if (a) m[b][i] <= c; q <= m[d[2]][d[1:0]]; end
endmodule

