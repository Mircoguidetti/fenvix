interface ib; logic [7:0] a, b; logic unused; modport x(input a, output b); endinterface
module mm(ib.x p); assign p.b = p.a + 1; endmodule
module t_u5(input clk, input [7:0] d, output logic [7:0] y); logic [7:0] w; function automatic [7:0] f(input [7:0] x); logic [7:0] t; t[3:0] = x[7:4]; t[7:4] = x[3:0]; return t; endfunction always_comb w = f(d); assign y = w; endmodule
