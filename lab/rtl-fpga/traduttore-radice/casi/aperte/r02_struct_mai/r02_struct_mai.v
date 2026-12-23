module q(input clk, input [7:0] a, output reg [7:0] o);
  logic [1:0][3:0] k;
  always @(posedge clk) o <= k ^ a;
endmodule
