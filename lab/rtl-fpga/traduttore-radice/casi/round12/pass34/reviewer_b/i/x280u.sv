module t(input logic clk, input logic [3:0] a, input logic [1:0] d, output logic [15:0] y); logic [1:16] v = 0; always @(posedge clk) v[($unsigned(~a) + 4'd15) +: 2] <= d; assign y = v; endmodule
