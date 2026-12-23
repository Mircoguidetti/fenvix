module case_true(input clk, input rst, input a, input b, input [3:0] c, input [7:0] d, input signed [7:0] e, input [1:0] i, output reg [15:0] q);
  always @(posedge clk) case (1'b1) a: q <= 1; b: q <= 2; c[1]: q <= 3; default: q <= 4; endcase
endmodule

