module for_down(input clk, input rst, input a, input b, input [3:0] c, input [7:0] d, input signed [7:0] e, input [1:0] i, output reg [15:0] q);
  reg [15:0] t; integer k; always @(posedge clk) begin t = 0; for (k = 7; k >= 0; k = k - 1) if (d[k]) t = k; q <= t; end
endmodule

