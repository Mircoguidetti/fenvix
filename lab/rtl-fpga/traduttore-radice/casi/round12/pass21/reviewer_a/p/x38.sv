 module m #(parameter logic [1:0][15:0] P=0)(output [31:0] g); assign g=P; endmodule 
module t(input clk, input logic c, input logic [31:0] s, input logic [7:0] a, b, output logic [31:0] g, h);
 m #(.P({8'd255+8'd1,16'd0})) u(g); assign h=0;
endmodule
