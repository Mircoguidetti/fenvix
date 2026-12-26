  module m #(parameter int P=0)(output [31:0] g); assign g=32'(P); endmodule 
module t(input clk, input logic c, input logic [31:0] s, input logic [7:0] a, b, output logic [31:0] g, h);
 localparam byte C=100,D=100; m #(.P(C+D)) u(g); assign h=200;
endmodule
