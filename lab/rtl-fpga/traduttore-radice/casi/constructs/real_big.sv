module real_big(input clk, input rst, input a, input b, input [3:0] c, input [7:0] d, input signed [7:0] e, input [1:0] i, output reg [15:0] q);
  reg [63:0] t; always @(posedge clk) begin t = 1.0e15 / 7; q <= t[15:0] + t[63:48]; end
endmodule

