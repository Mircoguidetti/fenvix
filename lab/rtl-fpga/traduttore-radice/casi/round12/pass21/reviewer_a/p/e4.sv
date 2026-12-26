
module t(input clk, input logic c, input logic [31:0] s, input logic [7:0] a, b, output logic [31:0] g, h);
 wire signed [3:0] x=a; always_comb casez (x) 5'b1111?: g=1; default: g=0; endcase always_comb h=0;
endmodule
