module sc4 #(parameter N=4)(input logic [N-1:0] a, output logic [N-1:0] y); assign y=a^(a>>1); endmodule
module ab4(input logic clk, input logic [15:0] a, output logic [15:0] q); sc4 u[3:0](.a(a),.y(q)); endmodule
