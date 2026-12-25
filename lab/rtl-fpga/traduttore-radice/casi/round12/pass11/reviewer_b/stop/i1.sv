// top=t
module t(input clk, rst, input [7:0] a, b, output reg [7:0] y, z, q, r); integer i; // shared loop variable, Verilog-95 style
 always @(a or b) begin y=0; for (i=0;i<8;i=i+1) y[i]=a[7-i]^b[i]; end
 always @(a or b) begin z=0; for (i=0;i<8;i=i+1) if (a[i]) z=z+b; end
 always @(posedge clk) if (rst) q<=0; else for (i=0;i<8;i=i+1) q[i]<=#1 y[i]|z[7-i];
 always @(posedge clk) if (rst) r<=0; else begin for (i=0;i<4;i=i+1) r[2*i+:2]<=#1 q[7-2*i-:2]; end endmodule
