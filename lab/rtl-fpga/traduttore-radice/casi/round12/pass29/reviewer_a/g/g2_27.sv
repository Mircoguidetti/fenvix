// if ((2'((g * g)) / 3) == 2'(g)) assign o[g*4 +: 4] = a[3:0]; else assign o[g*4 +: 4] = ~a[3:0];
module g2_27(input clk, input [7:0] a, output [31:0] o);
 localparam [7:0] P = 8'h12; localparam int W = 11; localparam [7:0] Q = 8'h9a;
 for (genvar g = 0; g < 8; g++) begin : G
  localparam int K = g;
  if ((2'((g * g)) / 3) == 2'(g)) assign o[g*4 +: 4] = a[3:0]; else assign o[g*4 +: 4] = ~a[3:0];
 end
endmodule
module s #(parameter R = 1)(input [7:0] a, output [3:0] y); assign y = a[3:0] ^ 4'(R) ^ {3'd0, R > 2}; endmodule
