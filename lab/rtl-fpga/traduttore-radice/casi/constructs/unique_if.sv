module unique_if(input clk, input rst, input a, input b, input [3:0] c, input [7:0] d, input signed [7:0] e, input [1:0] i, output reg [15:0] q);
  always @(posedge clk) unique if (i == 0) q <= 1; else if (i == 1) q <= 2; else if (i == 2) q <= 3;
endmodule

