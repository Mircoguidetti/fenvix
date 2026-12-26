  module m #(parameter logic [15:0] P=0)(output [31:0] g); assign g=32'(P); endmodule 
module t(input clk, input logic c, input logic [31:0] s, input logic [7:0] a, b, output logic [31:0] g, h);
 localparam logic [0:7] C=8'hf9; m #(.P(C[0:3]+C[4:7])) u(g); assign h=24;
endmodule
