module t_k9(input clk, input [7:0] a, output [7:0] o, output logic [7:0] q); always_ff @(posedge clk) q <= q + a; wire signed [15:0] d = -1, e = 0; assign o = e ** d + 3; endmodule
