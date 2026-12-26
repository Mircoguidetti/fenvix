
module t(input clk, input logic c, input logic [31:0] s, input logic [7:0] a, b, output logic [31:0] g, h);
 assign g=s**a[1:0]; assign h=a[1:0]==0?1:a[1:0]==1?s:a[1:0]==2?s*s:s*s*s;
endmodule
