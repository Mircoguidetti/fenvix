// gc6 gen loop with unsigned dec
module t(input [7:0] a, output [31:0] g, h); for (genvar i = 7; i >= 0; i -= 3) assign g[i] = a[i]; assign h = {24'b0, a & 8'b10010010}; assign g[31:8] = 0; assign g[0] = 0; assign {g[6:5], g[3:2]} = 0; endmodule
