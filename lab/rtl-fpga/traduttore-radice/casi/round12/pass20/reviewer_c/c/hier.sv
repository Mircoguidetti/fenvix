module c(input clk, input [7:0] a); logic [7:0] st; always_ff @(posedge clk) st <= st + a; endmodule
module t_hier(input clk, input [7:0] a, output [7:0] o); c u(clk, a); assign o = u.st ^ a; endmodule
