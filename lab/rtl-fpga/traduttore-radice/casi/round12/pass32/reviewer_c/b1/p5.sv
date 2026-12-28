module s(input clk, input [3:0] d, output logic [3:0] q); always_ff @(posedge clk) q <= d; endmodule
module t(input clk, input [3:0] d, output logic [3:0] o, z); logic [3:0] w [3] = '{4'd13, 4'd7, 4'd5}; s u(.clk, .d, .q(w[1])); logic [3:0] r = w[1]; logic [3:0] r2 = w[2]; always_ff @(posedge clk) begin r <= r + w[0] + w[2]; r2 <= r2 + 1; end assign o = r; assign z = w[1] ^ r2; endmodule
