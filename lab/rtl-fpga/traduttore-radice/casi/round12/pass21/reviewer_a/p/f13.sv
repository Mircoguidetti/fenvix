 module m #(parameter S=1'bx)(input [3:0] a, output logic [31:0] g); if (S==1'b0) assign g=1; else assign g=0; endmodule 
module t(input clk, input logic c, input logic [31:0] s, input logic [7:0] a, b, output logic [31:0] g, h);
 m u(a[3:0],g); assign h=0;
endmodule
