
module t(input clk, input logic c, input logic [31:0] s, input logic [7:0] a, b, output logic [31:0] g, h);
 always_comb begin g=0; unique if (a[1:0]==2) g=1; else if (a[1:0]==1) g=2; else g=3; end assign h=g;
endmodule
