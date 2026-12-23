module unique_case_true(input clk, input rst, input a, input b, input [3:0] c, input [7:0] d, input signed [7:0] e, input [1:0] i, output reg [15:0] q);
  always @(posedge clk) unique case (1'b1) a: q <= d; b: q <= c; default: q <= 7; endcase
endmodule
