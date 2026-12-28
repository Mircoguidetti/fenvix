module s(input clk, input [1:0] d, output logic [1:0] q); always_ff @(posedge clk) q <= d; endmodule
module t(input clk, input [1:0] d, output logic [3:0] o, z); logic [3:0] w = 4'd13; s u(.clk, .d, .q(w[1:0])); logic [1:0] r; initial r = w[3:2]; always_ff @(posedge clk) r <= r + 1; assign o = r; assign z = w; endmodule
