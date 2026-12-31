
module t(input logic clk, rst, en, input logic [31:0] a, b, input logic [3:0] i, j, output logic [31:0] y);
localparam logic [15:0][7:0] T = '{0: 1, 3: 7, default: 9}; assign y = T[i];
endmodule
