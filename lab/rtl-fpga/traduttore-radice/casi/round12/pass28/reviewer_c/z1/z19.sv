module _a(input [3:0] x, input [0:1] s, output [3:0] y); assign y = x + {s, s}; endmodule


















module z19(input clk, input [63:0] a, input [5:0] s, output logic [63:0] o, output [7:0] p); always_ff @(posedge clk) o <= a >> s | a << (7'd64 - s); assign p = $countones(a) - $clog2(17) + $onehot0(a[3:0]); endmodule

