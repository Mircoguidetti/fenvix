// if ({3'(((g + g) + (8'd32 ^ 2'd1))), 2'd1} != (W >> 4)) assign o[g*4 +: 4] = a[3:0]; else assign o[g*4 +: 4] = ~a[3:0];
module g2_84(input clk, input [7:0] a, output [31:0] o);
 localparam [7:0] P = 8'ha2; localparam int W = 7; localparam [7:0] Q = 8'h58;
 for (genvar g = 0; g < 8; g++) begin : G
  localparam [3:0] K = 6'(g);
  if ({3'(((g + g) + (8'd32 ^ 2'd1))), 2'd1} != (W >> 4)) assign o[g*4 +: 4] = a[3:0]; else assign o[g*4 +: 4] = ~a[3:0];
 end
endmodule
module s #(parameter signed [3:0] R = 1)(input [7:0] a, output [3:0] y); assign y = a[3:0] ^ 4'(R) ^ {3'd0, R > 2}; endmodule
