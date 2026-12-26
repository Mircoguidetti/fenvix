module sub(input clk, input [3:0] a = 4'hf, output logic [3:0] c); always_comb c = a + 1; endmodule
module c2(input clk, input [3:0] x, output [3:0] y); logic [3:0] g0 = 4'h9; always_ff @(posedge clk) g0 <= g0 + x; sub u(.clk, .a(g0), .c(y)); endmodule
