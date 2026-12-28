// o2 default and latch
module s(input e = 1'b1, input [3:0] a, output logic [3:0] q); always_latch if (e) q = a; endmodule
module t(input clk, input [3:0] a, output [3:0] y, z); s u(.a, .q(y)); wire k = clk & a[3]; s v(.e(k), .a, .q(z)); endmodule
