interface ib; logic [7:0] a, b; logic unused; modport x(input a, output b); endinterface
module mm(ib.x p); assign p.b = p.a + 1; endmodule
module t_u4(input clk, input [7:0] d, output logic [7:0] y); logic [7:0] w [4]; always_comb begin w[0] = d; w[1] = d+1; w[2] = d+2; end always_ff @(posedge clk) y <= w[0] ^ w[1] ^ w[2]; endmodule
