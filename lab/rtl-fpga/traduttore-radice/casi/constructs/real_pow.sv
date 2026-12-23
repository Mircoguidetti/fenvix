module real_pow(input clk, input rst, input a, input b, input [3:0] c, input [7:0] d, input signed [7:0] e, input [1:0] i, output reg [15:0] q);
  localparam integer N = 2.0 ** 3.3; always @(posedge clk) q <= N + d;
endmodule

