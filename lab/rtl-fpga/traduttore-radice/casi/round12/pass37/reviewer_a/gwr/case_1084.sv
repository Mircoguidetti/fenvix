module case_1084(input logic [2:0] i0, input logic [2:0] i1, input logic [2:0] i2, input logic [7:0] a,b, input logic c0,c1,c2,clk, output logic [7:0] o1, output logic [127:0] o2, output logic [7:0] o3,o4);
 logic [7:0] v; logic [3:0][3:0][7:0] t; logic [7:0] m [4][4];
 always_ff @(posedge clk) begin v[6+:1] <= 1'(c0^c1 - c0^c1);
 v[0+:1] <= 1'(m[3][1]);
 if(i0==1) begin v[5] <= 1'(1'(b>>2) & a[1]);
 t[(i1%4)][(i2%4)] <= 8'(8'(b>>1) - ^v); end else begin for(int j=0;j<4;j++) m[(i2%4)][j] <= 8'(b>>j)+8'(m[1][j]);
 for(int j=0;j<4;j++) t[(i0%4)][j] <= 8'(b>>j)^8'(t[2][3-j]); end
 m[1][(i1%4)] <= 8'(b>>5); end
 assign o4='0;
 assign o1=v; assign o2=t; assign o3=m[(i1%4)][0];
endmodule
