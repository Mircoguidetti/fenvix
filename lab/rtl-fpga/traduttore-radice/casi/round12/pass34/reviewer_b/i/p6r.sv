module t(input logic clk, input logic [2:0] u, input logic [7:0] w, output logic [1:0] y); logic [8:1] v; assign v = w; assign y = v[u +: 2]; endmodule
