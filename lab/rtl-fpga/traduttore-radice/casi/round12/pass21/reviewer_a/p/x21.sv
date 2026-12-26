 module m #(parameter P=1)(output [31:0] g); assign g=$bits(P); endmodule 
module t(input clk, input logic c, input logic [31:0] s, input logic [7:0] a, b, output logic [31:0] g, h);
 m #(.P(1'b0 == 1'b0)) u(g); assign h=1;
endmodule
