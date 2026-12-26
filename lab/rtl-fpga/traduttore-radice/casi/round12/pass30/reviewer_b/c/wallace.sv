// t - clk=2
module ha(input a,b,output s,c); assign s=a^b,c=a&b; endmodule
module fa(input a,b,ci,output s,c); wire x,y,z; ha h1(a,b,x,y); ha h2(x,ci,s,z); or(c,y,z); endmodule
module t(input clk, input [7:0] a,b, output reg [15:0] p); wire [7:0] pp[7:0]; wire [15:0] s[8:0], c[8:0]; genvar i,j; generate for(i=0;i<8;i=i+1) begin:r assign pp[i]=a&{8{b[i]}}; end assign s[0]=0,c[0]=0; for(i=0;i<8;i=i+1) begin:l wire [15:0] x={8'b0,pp[i]}<<i; wire [16:0] cc; assign cc[0]=0; for(j=0;j<16;j=j+1) begin:b fa f(s[i][j],c[i][j],x[j],s[i+1][j],cc[j+1]); end assign c[i+1]=cc[15:0]; end endgenerate always @(posedge clk) p<=s[8]+c[8]; endmodule
