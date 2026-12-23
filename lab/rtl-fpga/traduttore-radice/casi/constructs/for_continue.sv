module for_continue(input clk, input rst, input a, input b, input [3:0] c, input [7:0] d, input signed [7:0] e, input [1:0] i, output reg [15:0] q);
  reg [15:0] t; always @(posedge clk) begin t = 0; for (int k = 0; k < 8; k++) begin if (d[k]) continue; t = t + k; end q <= t; end
endmodule

