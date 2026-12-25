interface ib; logic [7:0] a, b; logic unused; modport x(input a, output b); endinterface
module mm(ib.x p); assign p.b = p.a + 1; endmodule
module t_u11(input clk, input [7:0] d, output logic [7:0] y); wire [7:0] w; pullup p[7:0](w); assign w = d[0] ? d : 'z; assign y = w; endmodule
