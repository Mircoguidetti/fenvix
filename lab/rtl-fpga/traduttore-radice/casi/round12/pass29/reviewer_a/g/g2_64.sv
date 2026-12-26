// assign o[g*4 +: 4] = 4'(((g % 2)) + a[3:0]);
module g2_64(input clk, input [7:0] a, output [31:0] o);
 localparam [7:0] P = 8'h7a; localparam W = 2; localparam [7:0] Q = 8'hba;
 for (genvar g = 0; g < 8; g++) begin : G
  localparam [3:0] K = 6'(W);
  assign o[g*4 +: 4] = 4'(((g % 2)) + a[3:0]);
 end
endmodule
module s #(parameter signed [3:0] R = 1)(input [7:0] a, output [3:0] y); assign y = a[3:0] ^ 4'(R) ^ {3'd0, R > 2}; endmodule
