module a7(input clk, input [1:0] i, input [0:0] v, input [63:0] j, input [31:0] w, output reg z, output reg y);
  always @(posedge clk) begin z <= v[i]; y <= w[j]; end
endmodule
