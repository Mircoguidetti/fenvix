package p; logic [3:0] w = 4'd6; endpackage
module s(input clk, output logic [3:0] q); always_ff @(posedge clk) q <= q + 1; endmodule
module t(input clk, output [3:0] y); s u(clk, p::w); assign y = p::w; endmodule
