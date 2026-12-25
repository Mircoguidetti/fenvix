interface ib; logic [7:0] a, b; logic unused; modport x(input a, output b); endinterface
module mm(ib.x p); assign p.b = p.a + 1; endmodule
module t_u17(input clk, input [7:0] d, output logic [7:0] y); logic [1:0][7:0] w; for (genvar g=0;g<2;g++) always_comb w[g] = d + g; assign y = w[0] ^ w[1]; endmodule
