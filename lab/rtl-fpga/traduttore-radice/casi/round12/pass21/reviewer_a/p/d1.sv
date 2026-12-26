 module m #(parameter P=1)(output [31:0] g); assign g=$bits(P); endmodule 
module t(input clk, input logic c, input logic [31:0] s, input logic [7:0] a, b, output logic [31:0] g, h);
 localparam [7:0] W=1; generate if (1) begin : B localparam W=1; end endgenerate m #(.P(W)) u(g); assign h=8;
endmodule
