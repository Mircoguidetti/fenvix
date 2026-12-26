 module m #(parameter logic [15:0] P=0)(output [31:0] g); assign g=P; endmodule 
module t(input clk, input logic c, input logic [31:0] s, input logic [7:0] a, b, output logic [31:0] g, h);
 localparam logic signed [3:0] S=15; m #(.P(S+4'sd0)) u(g); assign h=16'hffff;
endmodule
