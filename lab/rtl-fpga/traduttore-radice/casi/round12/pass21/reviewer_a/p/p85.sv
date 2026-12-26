 package q; typedef enum logic [2:0] {E0,E1} E; endpackage module m #(parameter P=1)(output [31:0] g); assign g=$bits(P); endmodule 
module t(input clk, input logic c, input logic [31:0] s, input logic [7:0] a, b, output logic [31:0] g, h);
  m #(.P(1 ? 4'd1 : 4'd0)) u(g); assign h=4;
endmodule
