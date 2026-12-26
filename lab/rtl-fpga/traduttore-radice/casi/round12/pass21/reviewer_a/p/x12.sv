 module m #(parameter logic [15:0] P=0)(output [31:0] g); assign g=P; endmodule 
module t(input clk, input logic c, input logic [31:0] s, input logic [7:0] a, b, output logic [31:0] g, h);
 localparam logic [7:0] W=200; function automatic int f(int x); localparam logic [15:0] W=3; return W+x; endfunction m #(.P(W+W)) u(g); assign h=400;
endmodule
