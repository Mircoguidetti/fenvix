module t(input clk, input signed [32:0] a, b, input v, input [7:0] d, output logic [7:0] y); logic signed [65:0] p; assign p = a * b; always_ff @(posedge clk) if (p[65] ^ v) y <= d; endmodule
