module t(input clk, input [3:0] d, output logic [7:0] o); logic signed [3:0] a; always_ff @(posedge clk) a <= d; assign o = {a} + 8'sd1 + a; endmodule
