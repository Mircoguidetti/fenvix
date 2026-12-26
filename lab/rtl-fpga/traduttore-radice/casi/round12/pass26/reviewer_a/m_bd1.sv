module chk(input clk, input [3:0] q, output logic bad); always_ff @(posedge clk) bad <= q == 9; endmodule
module dut(input clk, input [3:0] d, output logic [3:0] q); always_ff @(posedge clk) q <= q + d; endmodule
module bd1(input clk, input [3:0] d, output [3:0] q, output b); dut u(.*); assign b = u.c.bad; endmodule
bind dut chk c(.clk(clk), .q(q), .bad());
