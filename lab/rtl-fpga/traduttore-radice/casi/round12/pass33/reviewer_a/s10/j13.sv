module s(input clk, input [3:0] k, output logic [3:0] q); logic [3:0] r = k; always_ff @(posedge clk) r <= r + 1; assign q = r; endmodule
module m(input clk, input [3:0] k, output [3:0] q); s u(clk, k + 4'd1, q); endmodule
module t(input clk, output [3:0] y, z); m u(clk, 4'd3, y); m v(clk, 4'd8, z); endmodule
