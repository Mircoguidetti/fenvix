 module m #(parameter int P=0)(output [31:0] g); assign g=P; endmodule 
module t(input clk, input logic c, input logic [31:0] s, input logic [7:0] a, b, output logic [31:0] g, h);
 typedef enum logic [1:0] {A,B,C,D} E; m #(.P(D+B)) u(g); assign h=4;
endmodule
