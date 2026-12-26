 package q; typedef enum logic [2:0] {E0,E1=3,E2=4} E; endpackage module m #(parameter logic [15:0] P=0)(output [31:0] g); assign g=32'(P); endmodule 
module t(input clk, input logic c, input logic [31:0] s, input logic [7:0] a, b, output logic [31:0] g, h);
 import q::*; m #(.P(E1+E2)) u(g); assign h=7;
endmodule
