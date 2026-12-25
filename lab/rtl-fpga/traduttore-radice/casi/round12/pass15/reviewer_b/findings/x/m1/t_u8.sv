interface ib; logic [7:0] a, b; logic unused; modport x(input a, output b); endinterface
module mm(ib.x p); assign p.b = p.a + 1; endmodule
module t_u8(input clk, input [7:0] d, input [2:0] i, output logic [7:0] y); logic [7:0] w; always_comb begin w = 0; w[i] = d[0]; end assign y = w; endmodule
