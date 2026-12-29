module s(input clk, input [3:0] d, input e = 1'b1, output logic [3:0] q); always @(posedge clk or negedge e) if (!e) q <= 9; else q <= q + 1; endmodule
module t(input clk, input [3:0] d, output [3:0] o, output logic [3:0] o2); logic k; wire c = clk; always_ff @(posedge c) k <= ~k; s u(.clk, .d, .e(k), .q(o)); always_ff @(posedge clk) o2 <= o2 ^ o; endmodule
