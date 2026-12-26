// if ((g + (8'd156 + (W - K))) > (g & Q[g])) assign o[g*4 +: 4] = a[3:0]; else assign o[g*4 +: 4] = ~a[3:0];
module g2_12(input clk, input [7:0] a, output [31:0] o);
 localparam [7:0] P = 8'h1d; localparam W = 5; localparam [7:0] Q = 8'he;
 for (genvar g = 0; g < 8; g++) begin : G
  localparam int K = (g - g);
  if ((g + (8'd156 + (W - K))) > (g & Q[g])) assign o[g*4 +: 4] = a[3:0]; else assign o[g*4 +: 4] = ~a[3:0];
 end
endmodule
module s #(parameter signed [3:0] R = 1)(input [7:0] a, output [3:0] y); assign y = a[3:0] ^ 4'(R) ^ {3'd0, R > 2}; endmodule
