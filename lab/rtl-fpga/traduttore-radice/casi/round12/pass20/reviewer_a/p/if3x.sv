interface I #(parameter W = 8); logic [W-1:0] x; endinterface module v(interface z, output [31:0] y); assign y = z.x + $bits(z.x); endmodule
module t(input clk, input [7:0] a, b, input signed [7:0] s, q, input [31:0] w, input c, output logic [31:0] o, e);
I i(); assign i.x = a; v u(i, o); assign e = $bits(i.x) + 8'(a);
endmodule
