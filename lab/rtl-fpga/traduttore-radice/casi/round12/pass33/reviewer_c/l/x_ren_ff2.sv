module s(input clk, input [3:0] d, input e = 1'b1, output logic [3:0] q); logic r; always @(posedge clk) r <= e; always @(negedge clk) q <= {4{r}}; endmodule
module t(input clk, input [3:0] d, output [3:0] o, output logic [3:0] o2); logic k; wire c = clk; always_ff @(posedge c) k <= ~k; s u(.clk, .d, .e(k), .q(o)); always_ff @(posedge clk) o2 <= o2 ^ o; endmodule
