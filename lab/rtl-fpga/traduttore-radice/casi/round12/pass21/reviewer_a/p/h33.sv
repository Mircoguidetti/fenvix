
module t(input clk, input logic c, input logic [31:0] s, input logic [7:0] a, b, output logic [31:0] g, h);
 always_comb begin g=0; for (int i=0,j=7;i<j;i++,j--) g[i]=a[i]^a[j]; end assign h={a[3]^a[4],a[2]^a[5],a[1]^a[6],a[0]^a[7]};
endmodule
