module case_1004(input logic [1:0] i0, input logic [1:0] i1, input logic [1:0] i2, input logic [23:0] a,b, input logic c0,c1,c2,clk, output logic [23:0] o1, output logic [59:0] o2, output logic [3:0] o3,o4);
 logic [23:0] v; logic [4:0][2:0][3:0] t; logic [3:0] m [5][3];
 always_ff @(posedge clk) begin v[1+:19] <= 19'(19'(t[2][2]) | 19'(m[1][2]));
 v[20+:4] <= 4'(a);
 for(int j=2;j>=0;j--) t[2][j] <= 4'(b>>j)^4'(t[(i2%5)][2-j]); end
 assign o4='0;
 assign o1=v; assign o2=t; assign o3=m[(i1%5)][0];
endmodule
