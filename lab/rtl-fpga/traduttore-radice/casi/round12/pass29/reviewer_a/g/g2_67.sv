// localparam [5:0] R = ((g >> 1) + ((K + Q[g]) << 4)); assign o[g*4 +: 4] = a[3:0] ^ 4'(R);
module g2_67(input clk, input [7:0] a, output [31:0] o);
 localparam [7:0] P = 8'h42; localparam W = 8; localparam [7:0] Q = 8'ha6;
 for (genvar g = 0; g < 8; g++) begin : G
  localparam signed [4:0] K = 4'(2'd1);
  localparam [5:0] R = ((g >> 1) + ((K + Q[g]) << 4)); assign o[g*4 +: 4] = a[3:0] ^ 4'(R);
 end
endmodule
module s #(parameter int R = 1)(input [7:0] a, output [3:0] y); assign y = a[3:0] ^ 4'(R) ^ {3'd0, R > 2}; endmodule
