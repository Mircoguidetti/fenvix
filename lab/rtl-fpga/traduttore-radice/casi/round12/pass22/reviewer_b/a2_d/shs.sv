module t(input clk, input [7:0] a, input [67:0] b, input [1:0] c,d, output [15:0] y,e,y1,e1,y2,e2, y3,e3);
assign y=a<<b; assign e= b<16 ? a<<b[3:0] : 0; assign y1=a<<(c+d); wire [1:0] s=c+d; assign e1=a<<s; wire [3:0] v=a[3:0]; assign y2=v[c+d]; assign e2=v[s]; assign y3={64'd0,b[67:64]}>>{b[32:29],30'd0}; assign e3= b[32:29]==0?b[67:64]:0;
endmodule
