module unary_minus_width(input clk, input rst, input a, input b, input [3:0] c, input [7:0] d, input signed [7:0] e, input [1:0] i, output reg [15:0] q);
  wire [3:0] n = -c; always @(posedge clk) q <= n + -c + (-c >> 1);
endmodule

