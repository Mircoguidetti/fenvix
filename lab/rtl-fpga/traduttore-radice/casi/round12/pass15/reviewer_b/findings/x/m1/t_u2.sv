interface ib; logic [7:0] a, b; logic unused; modport x(input a, output b); endinterface
module mm(ib.x p); assign p.b = p.a + 1; endmodule
module t_u2(input clk, input [7:0] d, output [7:0] y); int i; logic [7:0] w; always_comb for (i=0;i<8;i++) w[i] = d[7-i]; assign y = w; endmodule
