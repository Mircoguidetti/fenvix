module cond_gate(input clk, input rst, input a, input b, input [3:0] c, input [7:0] d, input signed [7:0] e, input [1:0] i, output reg [15:0] q);
  wire w; bufif1 g(w, a, b); always @(posedge clk) q <= {b & w, d};
endmodule

