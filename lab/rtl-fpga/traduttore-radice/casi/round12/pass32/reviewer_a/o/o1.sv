// o1 initial with a port through a default and used in a posedge
module s(input clk, input e = 1'b1, input [3:0] a, output logic [3:0] q); always_ff @(posedge clk) if (e) q <= a; endmodule
module t(input clk, input [3:0] a, output [3:0] y, z); s u(.clk, .a, .q(y)); wire k = a[0]; s v(.clk, .e(k), .a, .q(z)); endmodule
