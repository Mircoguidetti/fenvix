// localparam [5:0] R = {3'(g), 2'd1}; assign o[g*4 +: 4] = a[3:0] ^ 4'(R);
module g4_46(input clk, input [7:0] a, output [31:0] o);
 localparam [7:0] P = 8'hd4; localparam [3:0] W = 11; localparam [7:0] Q = 8'hd5;
 for (genvar g = 0; g < 8; g++) begin : G
  localparam logic [2:0] K = (g - -1);
  localparam [5:0] R = {3'(g), 2'd1}; assign o[g*4 +: 4] = a[3:0] ^ 4'(R);
 end
endmodule
module s #(parameter R = 1)(input [7:0] a, output [3:0] y); assign y = a[3:0] ^ 4'(R) ^ {3'd0, R > 2}; endmodule
