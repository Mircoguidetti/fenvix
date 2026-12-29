module case_1068(input logic [1:0] i0, input logic [1:0] i1, input logic [1:0] i2, input logic [7:0] a,b, input logic c0,c1,c2,clk, output logic [7:0] o1, output logic [63:0] o2, output logic [3:0] o3,o4);
 logic [7:0] v; logic [3:0][3:0][3:0] t; logic [3:0] m [4][4];
 always_comb begin v='0; t='0; m='{default:'0};
 if(v[0]) begin m[(i0%4)][3] = 4'(a+b);
 for(int k=0;k<4;k++) m[(i0%4)][k] = 4'(b>>k)+4'(m[(i2%4)][k]);
 for(int k=0;k<4;k++) m[(i2%4)][k] = 4'(b>>k)+4'(m[1][k]); end else begin for(int k=0;k<4;k++) m[k][(i1%4)] = 4'(a>>k); end
 for(int j=0;j<4;j++) m[1][j] = 4'(b>>j)+4'(m[(i2%4)][j]);
 v[0+:6] = a[3];
 m[(i1%4)][1] = v[6]; end
 assign o4='0;
 assign o1=v; assign o2=t; assign o3=m[(i1%4)][(i0%4)];
endmodule
