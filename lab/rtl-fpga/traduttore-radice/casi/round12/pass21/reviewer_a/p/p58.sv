  module m #(parameter logic [15:0] P=0)(output [31:0] g); assign g=32'(P); endmodule 
module t(input clk, input logic c, input logic [31:0] s, input logic [7:0] a, b, output logic [31:0] g, h);
 localparam W=8; m #(.P((W+1)'(200)+W'(200))) u(g); assign h=400;
endmodule
