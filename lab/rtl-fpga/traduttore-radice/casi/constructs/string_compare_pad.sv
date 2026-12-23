module string_compare_pad(input clk, input rst, input a, input b, input [3:0] c, input [7:0] d, input signed [7:0] e, input [1:0] i, output reg [15:0] q);
  parameter [47:0] M = "AB"; always @(posedge clk) if (M == "AB") q <= M[15:0] ^ d; else q <= e;
endmodule

