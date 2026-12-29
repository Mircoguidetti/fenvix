module case_1013(input logic [2:0] i0, input logic [2:0] i1, input logic [2:0] i2, input logic [7:0] a,b, input logic c0,c1,c2,clk, output logic [7:0] o1, output logic [47:0] o2, output logic [3:0] o3,o4);
 logic [7:0] v; logic [3:0][2:0][3:0] t; logic [3:0] m [4][3];
 always_ff @(posedge clk) begin v[6] <= 1'(b>>0);
 v[1] <= 1'(a[4] + 1'(m[1][2]));
 for(int k=0;k<8;k++) if(k!=6) v[k] <= k>0?v[k-1]^a[k]:a[0];
 v[0+:4] <= 4'(^v + 4'(a+b)); end
logic [3:0] n [4][3]; always_ff @(posedge clk) if(c0) n[3][0]<=4'(a>>0); always_ff @(posedge clk) if(c1) n[(i2%4)][1]<=4'(a>>1); always_ff @(posedge clk) if(c2) n[(i0%4)][2]<=4'(a>>2);
 assign o4=n[(i1%4)][2];
 assign o1=v; assign o2=t; assign o3=m[(i1%4)][(i1%3)];
endmodule
