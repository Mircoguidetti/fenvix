//T d_iface
module d_iface(input logic clk, input logic [7:0] a, b, input logic [2:0] i, input logic s, output logic [7:0] y, output logic [7:0] z);
bus v(); assign v.d = a; m1 u(v, y); assign z = v.d / v.d; endmodule interface bus; logic [7:0] d; endinterface module m1(bus v, output [7:0] y); assign y = v.d / v.d;
endmodule
