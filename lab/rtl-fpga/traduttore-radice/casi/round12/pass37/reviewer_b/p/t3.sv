// ripple carry / prefix in one vector via generate
module t3(input clk,input [31:0] a,b,input c,output [31:0] s,output co); wire [32:0] k; assign k[0]=c; for(genvar i=0;i<32;i++) begin assign s[i]=a[i]^b[i]^k[i]; assign k[i+1]=a[i]&b[i]|k[i]&(a[i]^b[i]); end assign co=k[32]; endmodule
