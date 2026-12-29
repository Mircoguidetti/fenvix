module s(input clk, input [3:0] d); logic [3:0] q; always_ff @(posedge clk) q <= q + d; endmodule
module t(input clk, input [3:0] d, output [3:0] o, output logic [3:0] r); logic [3:0] w; s u(.clk, .d); initial u.q = 4'd3; assign w = u.q; assign o = w; always @(w) r = r + 1; endmodule
