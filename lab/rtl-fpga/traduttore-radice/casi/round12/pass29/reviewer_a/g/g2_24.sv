// localparam [5:0] R = g; assign o[g*4 +: 4] = a[3:0] ^ 4'(R);
module g2_24(input clk, input [7:0] a, output [31:0] o);
 localparam [7:0] P = 8'h68; localparam int W = 10; localparam [7:0] Q = 8'h5f;
 for (genvar g = 0; g < 8; g++) begin : G
  localparam [3:0] K = (4'd8 | 5'sd13);
  localparam [5:0] R = g; assign o[g*4 +: 4] = a[3:0] ^ 4'(R);
 end
endmodule
module s #(parameter R = 1)(input [7:0] a, output [3:0] y); assign y = a[3:0] ^ 4'(R) ^ {3'd0, R > 2}; endmodule
