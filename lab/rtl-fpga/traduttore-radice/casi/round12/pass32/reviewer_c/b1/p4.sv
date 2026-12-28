module s(input clk, input [1:0] d, output logic [1:0] q); always_ff @(posedge clk) q <= d; endmodule
module t(input clk, input [1:0] d, output logic [3:0] o, z); logic [3:0] w [3] = '{4'd13, 4'd7, 4'd5}; s u(.clk, .d, .q(w[1][1:0])); logic [3:0] r = w[1]; always_ff @(posedge clk) r <= r + w[0] + w[2]; assign o = r; assign z = w[1]; endmodule
