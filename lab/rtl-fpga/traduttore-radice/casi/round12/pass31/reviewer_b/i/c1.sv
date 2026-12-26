module sub(input clk, input [3:0] a = 4'hf, output logic [3:0] q); always_ff @(negedge clk) q <= q + a; endmodule
module c1(input clk, input [3:0] x, output [3:0] y, output logic [3:0] z); logic [3:0] g0 = 4'h9; always_ff @(posedge clk) g0 <= g0 + x; sub u(.clk, .a(g0), .q(y)); initial z = g0; always_ff @(posedge clk) z <= z + x; endmodule
