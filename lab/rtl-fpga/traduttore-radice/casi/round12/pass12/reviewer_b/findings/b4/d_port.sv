//T d_port
module d_port(input logic clk, input logic [7:0] a, b, input logic [2:0] i, input logic s, output logic [7:0] y, output logic [7:0] z);
sub s0(.a(a/a), .b(b/a), .y(y)); sub s1(.a(b), .b(b), .y(z)); endmodule module sub(input [7:0] a,b, output [7:0] y); assign y = a + b/a;
endmodule
