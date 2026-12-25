interface ib; logic [7:0] a, b; logic unused; modport x(input a, output b); endinterface
module mm(ib.x p); assign p.b = p.a + 1; endmodule
module t_u1(input clk, input [7:0] d, output [3:0] y); logic [7:0] w; assign w[3:0] = d[3:0]; assign y = w[3:0]; endmodule
