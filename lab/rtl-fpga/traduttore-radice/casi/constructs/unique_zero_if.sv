module unique_zero_if(input clk, input rst, input a, input b, input [3:0] c, input [7:0] d, input signed [7:0] e, input [1:0] i, output reg [15:0] q);
  always @(posedge clk) unique0 if (a) q <= d; else if (b) q <= c;
endmodule

