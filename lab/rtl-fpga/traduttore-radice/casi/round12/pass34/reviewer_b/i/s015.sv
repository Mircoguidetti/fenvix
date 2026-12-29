module t(input logic clk, input logic signed [3:0] s, input logic d, output logic [15:0] y); logic [0:15] v = 0; always_ff @(posedge clk) v[s] <= d; assign y = v; endmodule
