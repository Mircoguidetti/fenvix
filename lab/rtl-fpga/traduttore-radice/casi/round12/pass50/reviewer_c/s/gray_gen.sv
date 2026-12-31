
module gray_gen (input logic clk, rst_n, v, input logic [2:0] a, b, input logic [15:0] d, e, output logic [15:0] y);
logic [15:0] g; assign g = d ^ (d >> 1); for (genvar i = 0; i < 16; i++) assign y[i] = ^g[15:i];
endmodule
