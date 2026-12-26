module cell_(input a,b,c, output s,co); assign {co,s}=a+b+c; endmodule
module t(input clk, input [7:0] a,b, input c, output [8:0] y,e); wire [8:0] k; assign k[0]=c; cell_ x[7:0](a,b,k[7:0],y[7:0],k[8:1]); assign y[8]=k[8]; assign e=a+b+c; endmodule
