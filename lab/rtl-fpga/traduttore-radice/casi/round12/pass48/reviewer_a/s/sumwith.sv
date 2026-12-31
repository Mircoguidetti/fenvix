
module t(input logic clk, rst, en, input logic [31:0] a, b, input logic [3:0] i, j, output logic [31:0] y);
logic [7:0] m [4]; assign m = '{a[7:0], a[15:8], b[7:0], b[15:8]}; assign y = m.sum();
endmodule
