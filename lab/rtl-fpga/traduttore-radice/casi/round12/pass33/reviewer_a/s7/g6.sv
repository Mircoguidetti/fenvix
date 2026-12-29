module s(input clk, input e = 1'b1, input [3:0] d, output logic [3:0] q); always_ff @(posedge clk) if (e) q <= d; endmodule
module t(input clk, input [3:0] a, output [3:0] y, z); s u(.clk, .d(a), .q(y)); s v(.clk, .e(), .d(a), .q(z)); endmodule
