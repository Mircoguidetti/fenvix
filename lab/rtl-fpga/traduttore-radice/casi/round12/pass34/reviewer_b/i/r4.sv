module t(input logic clk, input logic [3:0] a, input logic [1:0] d, output logic [11:0] y); logic [0:5][1:0] v = 0; always @(posedge clk) v[a[2:0] ^ 3'd1] <= d; assign y = v; endmodule
