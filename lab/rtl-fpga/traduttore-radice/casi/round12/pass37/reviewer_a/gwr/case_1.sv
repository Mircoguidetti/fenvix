module case_1(input logic [2:0] i0, input logic [2:0] i1, input logic [2:0] i2, input logic [15:0] a,b, input logic c0,c1,c2,clk, output logic [15:0] o1, output logic [23:0] o2, output logic [2:0] o3,o4);
 logic [15:0] v; logic [1:0][3:0][2:0] t; logic [2:0] m [2][4];
 always_comb begin v=a; t=24'(b); for(int x=0;x<2;x++) for(int y=0;y<4;y++) m[x][y]=3'(a>>(x+y));
 for(int k=0;k<2;k++) m[k][0] = 3'(a>>k);
 m[1][(i1<4?i1:0)] = 3'(a+b);
 t[1][(i0%4)] = 3'(b[14] & b[2]);
 for(int j=1;j>=0;j--) m[j][(i2%4)] = 3'(a>>j); end
 assign o4='0;
 assign o1=v; assign o2=t; assign o3=m[(i0<2?i0:0)][(i2<4?i2:0)];
endmodule
