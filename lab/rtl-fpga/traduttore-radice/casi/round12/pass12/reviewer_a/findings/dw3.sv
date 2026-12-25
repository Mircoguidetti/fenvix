interface ifcc(input logic clk); logic [7:0] a, b; modport m(input a, input b); endinterface
module subb(ifcc.m p, output [7:0] y); assign y = p.a / p.b; endmodule
module dw3(input clk, input [7:0] a, input [1:0] s, output [7:0] y);
 ifcc i(clk); assign i.a = a; assign i.b = a; subb u(i, y);
endmodule
