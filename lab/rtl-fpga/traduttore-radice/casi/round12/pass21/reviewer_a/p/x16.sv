 module m #(parameter logic [15:0] P=0)(output [31:0] g); assign g=P; endmodule module n #(parameter W=8'd1)(output [31:0] g); m #(.P(W+W)) u(g); endmodule 
module t(input clk, input logic c, input logic [31:0] s, input logic [7:0] a, b, output logic [31:0] g, h);
 n #(.W(8'd200)) u(g); assign h=400;
endmodule
