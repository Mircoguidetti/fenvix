module xn2(input [15:0] d, output [15:0] o); assign o=d; endmodule
module tn2(input clk, en, input [15:0] a, b, output logic [63:0] y, e); wire [1:0][15:0] o; xn2 u[1:0](a[7:0]+b[7:0],o); assign y=o[0]; assign e=16'(a[7:0])+16'(b[7:0]); endmodule 
