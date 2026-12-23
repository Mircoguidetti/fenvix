module gate_strength(input clk, input rst, input a, input b, input [3:0] c, input [7:0] d, input signed [7:0] e, input [1:0] i, output reg [15:0] q);
  wire w; and (strong0, weak1) g(w, a, b); always @(posedge clk) q <= {w, d};
endmodule

