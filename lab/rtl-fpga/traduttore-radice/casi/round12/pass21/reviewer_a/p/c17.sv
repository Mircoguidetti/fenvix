 module m #(parameter [3:0] S=0)(output [31:0] g); if (S==4'b1000) assign g=1; else assign g=0; endmodule 
module t(input clk, input logic c, input logic [31:0] s, input logic [7:0] a, b, output logic [31:0] g, h);
 localparam [3:0] Z=4'b1x00; m #(.S(Z)) u(g); assign h=0;
endmodule
