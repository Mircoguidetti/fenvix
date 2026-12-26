
module t(input clk, input logic c, input logic [31:0] s, input logic [7:0] a, b, output logic [31:0] g, h);
 generate for (genvar i=7;i>=0;i--) assign g[i]=^a[i:0]; endgenerate assign g[31:8]=0; always_comb begin h=0; for (int i=0;i<8;i++) begin h[i]=0; for (int j=0;j<=i;j++) h[i]^=a[j]; end end
endmodule
