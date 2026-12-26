interface i7 #(parameter W=4)(input clk); logic [W-1:0] d; modport m(output d); modport s(input d); endinterface module q7(i7.m p, input [3:0] v); assign p.d=v; endmodule
module tx7(input clk, en, input [15:0] a, b, output logic [63:0] y, e); i7 u(clk); q7 z(.p(u),.v(a[3:0])); assign y=u.d; assign e=a[3:0]; endmodule 
