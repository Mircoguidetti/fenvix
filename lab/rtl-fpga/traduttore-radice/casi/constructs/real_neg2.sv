module real_neg2(input clk, input rst, input a, input b, input [3:0] c, input [7:0] d, input signed [7:0] e, input [1:0] i, output reg [15:0] q);
  always @(posedge clk) q <= int'(-2.4) * int'(-0.5) + d; 
endmodule

