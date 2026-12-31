
module t(input logic clk, rst, en, input logic [31:0] a, b, input logic [3:0] i, j, output logic [31:0] y);
wire [7:0] w; assign w = en ? a[7:0] : 8'bz; assign w = !en ? b[7:0] : 8'bz; assign y = w;
endmodule
