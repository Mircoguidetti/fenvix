module s(input clk, input [3:0] k, output logic [3:0] q); logic [3:0] r = k; always_ff @(posedge clk) r <= r + k; assign q = r; endmodule
module t(input clk, output [3:0] y); s u(clk, 4'd3, y); endmodule
