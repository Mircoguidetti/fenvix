module s(input clk, input [3:0] d, input e = 1'b1, output [3:0] q); logic [3:0] m [0:1]; always @(posedge clk) m[e] <= d; assign q = m[1]; endmodule
module t(input clk, input [3:0] d, output [3:0] o, output logic [3:0] o2); logic k; wire c = clk; always_ff @(posedge c) k <= ~k; s u(.clk, .d, .e(k), .q(o)); always_ff @(posedge clk) o2 <= o2 ^ o; endmodule
