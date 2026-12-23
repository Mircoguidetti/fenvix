module case_inside(input clk, input rst, input a, input b, input [3:0] c, input [7:0] d, input signed [7:0] e, input [1:0] i, output reg [15:0] q);
  always @(posedge clk) case (d) inside 3, [10:40]: q <= 1; 8'b1???0001: q <= 2; default: q <= 3; endcase
endmodule

