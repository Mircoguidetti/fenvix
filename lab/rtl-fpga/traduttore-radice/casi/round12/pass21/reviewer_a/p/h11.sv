
module t(input clk, input logic c, input logic [31:0] s, input logic [7:0] a, b, output logic [31:0] g, h);
 always_comb case (a) 8'b1xxx_xxxx: g=1; default: g=3; endcase assign h=3;
endmodule
