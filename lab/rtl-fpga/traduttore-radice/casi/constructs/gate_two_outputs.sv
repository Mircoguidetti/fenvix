module gate_two_outputs(input clk, input rst, input a, input b, input [3:0] c, input [7:0] d, input signed [7:0] e, input [1:0] i, output reg [15:0] q);
  wire x, y; buf (x, y, a); not n1(q1, b); wire q1; always @(posedge clk) q <= {x, y, q1};
endmodule

