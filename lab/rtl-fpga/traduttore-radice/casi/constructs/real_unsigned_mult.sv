module real_unsigned_mult(input clk, input rst, input a, input b, input [3:0] c, input [7:0] d, input signed [7:0] e, input [1:0] i, output reg [15:0] q);
  localparam real T = 8.68; always @(posedge clk) q <= d * int'(T) + $unsigned(int'(T * 3));
endmodule

