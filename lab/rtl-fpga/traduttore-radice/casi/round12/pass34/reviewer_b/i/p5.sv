module t(input logic clk, input logic [2:0] u, input logic [1:0] d, output logic [5:0] y); logic [9:4] v = 0; always @(posedge clk) v[u +: 2] <= d; assign y = v; endmodule
