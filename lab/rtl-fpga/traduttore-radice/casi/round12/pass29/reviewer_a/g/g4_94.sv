// if (K < (K + g)) assign o[g*4 +: 4] = a[3:0]; else assign o[g*4 +: 4] = ~a[3:0];
module g4_94(input clk, input [7:0] a, output [31:0] o);
 localparam [7:0] P = 8'h30; localparam W = 8; localparam [7:0] Q = 8'hf6;
 for (genvar g = 0; g < 8; g++) begin : G
  localparam int K = 3'(8'd251);
  if (K < (K + g)) assign o[g*4 +: 4] = a[3:0]; else assign o[g*4 +: 4] = ~a[3:0];
 end
endmodule
module s #(parameter R = 1)(input [7:0] a, output [3:0] y); assign y = a[3:0] ^ 4'(R) ^ {3'd0, R > 2}; endmodule
