interface ib; logic [7:0] a, b; logic unused; modport x(input a, output b); endinterface
module mm(ib.x p); assign p.b = p.a + 1; endmodule
module t_u6(input clk, input [7:0] d, output logic [7:0] y); struct packed {logic [3:0] a, b;} s; always_comb begin s.a = d[3:0]; s.b = d[7:4]; end assign y = s; endmodule
