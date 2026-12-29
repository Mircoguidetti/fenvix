module s(input clk, input [3:0] d, output logic [3:0] q); logic [3:0] m [0:1]; always_ff @(posedge clk) m[d[0]] <= d; assign q = m[1]; endmodule
module t(input clk, input [3:0] d, output [3:0] o, output logic [3:0] n); struct packed { logic [3:0] f; } w = 4'd6; s u(.clk, .d, .q(w.f)); assign o = w; always @(w) n = n + 1; endmodule
