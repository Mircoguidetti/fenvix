//T d_bigk
module d_bigk(input logic clk, input logic [7:0] a, b, input logic [2:0] i, input logic s, output logic [7:0] y, output logic [7:0] z);
assign y = (a+b)/(b+a); assign z = (a*b)/(b*a);
endmodule
