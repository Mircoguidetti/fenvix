// localparam int R = 2'd0; assign o[g*4 +: 4] = a[3:0] ^ 4'(R);
module g3_93(input clk, input [7:0] a, output [31:0] o);
 localparam [7:0] P = 8'h76; localparam int W = 2; localparam [7:0] Q = 8'h5a;
 for (genvar g = 0; g < 8; g++) begin : G
  localparam logic [2:0] K = (g * W);
  localparam int R = 2'd0; assign o[g*4 +: 4] = a[3:0] ^ 4'(R);
 end
endmodule
module s #(parameter [3:0] R = 1)(input [7:0] a, output [3:0] y); assign y = a[3:0] ^ 4'(R) ^ {3'd0, R > 2}; endmodule
