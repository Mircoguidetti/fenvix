 module m #(parameter P=0, Q=P)(output [31:0] g); assign g=$bits(Q); endmodule 
module t(input clk, input logic c, input logic [31:0] s, input logic [7:0] a, b, output logic [31:0] g, h);
 m #(.P(4'd3)) u(g); assign h=4;
endmodule
