module case_1003(input logic [1:0] i0, input logic [1:0] i1, input logic [1:0] i2, input logic [7:0] a,b, input logic c0,c1,c2,clk, output logic [7:0] o1, output logic [23:0] o2, output logic [2:0] o3,o4);
 logic [7:0] v; logic [3:0][1:0][2:0] t; logic [2:0] m [4][2];
 always_ff @(posedge clk) begin for(int j=1;j>=0;j--) m[(i1%4)][j] <= 3'(b>>j)+3'(m[(i0%4)][j]);
 for(int j=1;j>=0;j--) m[(i1%4)][j] <= 3'(b>>j)+3'(m[1][j]);
 for(int k=3;k>=0;k--) m[k][1] <= 3'(a>>k);
 m[0][(i1%2)] <= 3'(a+b);
 for(int k=0;k<2;k++) m[(i1%4)][k] <= 3'(b>>k)+3'(m[(i2%4)][k]); end
logic [2:0] n [4][2]; always_ff @(posedge clk) if(c0) n[0][0]<=3'(a>>0); always_ff @(posedge clk) if(c1) n[0][1]<=3'(a>>1);
 assign o4=n[1][1];
 assign o1=v; assign o2=t; assign o3=m[(i1%4)][(i1%2)];
endmodule
