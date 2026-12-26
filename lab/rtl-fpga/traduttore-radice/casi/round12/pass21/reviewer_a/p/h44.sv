
module t(input clk, input logic c, input logic [31:0] s, input logic [7:0] a, b, output logic [31:0] g, h);
 always_comb begin logic [7:0] t; t=a; t-=b; g=t<0; end assign h=0;
endmodule
