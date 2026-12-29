module chk(input clk, input [3:0] q, output logic [3:0] mx); always_ff @(posedge clk) if (q > mx) mx <= q; endmodule
module d(input clk, input [3:0] i, output logic [3:0] q); always_ff @(posedge clk) q <= i; endmodule
module t(input clk, input [3:0] i, output [3:0] q, m); d u(.*); bind d chk c(.clk, .q, .mx()); assign m = u.c.mx; endmodule
