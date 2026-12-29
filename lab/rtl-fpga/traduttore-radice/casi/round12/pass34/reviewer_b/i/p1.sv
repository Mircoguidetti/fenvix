module t(input logic clk, input logic signed [3:0] s, input logic [1:0] d, output logic [15:0] y); logic [15:0] v = 0; always @(posedge clk) v[s +: 2] <= d; assign y = v; endmodule
