module t(input logic clk, input logic signed [2:0] s, input logic d, output logic [4:0] y); logic [0:4] v = 0; always @(posedge clk) v[s] <= d; assign y = v; endmodule
