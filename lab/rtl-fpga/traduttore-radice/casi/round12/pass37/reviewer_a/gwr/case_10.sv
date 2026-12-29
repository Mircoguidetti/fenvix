module case_10(input logic [1:0] i0, input logic [1:0] i1, input logic [1:0] i2, input logic [23:0] a,b, input logic c0,c1,c2,clk, output logic [23:0] o1, output logic [71:0] o2, output logic [7:0] o3,o4);
 logic [23:0] v; logic [2:0][2:0][7:0] t; logic [7:0] m [3][3];
 always_ff @(posedge clk) begin if(v[0]) begin if(c1) begin m[0][0] <= 8'(m[i0<3?i0:0][2]);
 for(int j=0;j<3;j++) m[j][(i0<3?i0:1)] <= 8'(a>>j);
 for(int j=2;j>=0;j--) m[(i2<3?i2:0)][j] <= 8'(b>>j)+8'(m[2][j]); end else begin v[3+:11] <= 11'(b[6] | 11'(b>>23));
 v[20] <= 1'(b[14] + 1'(m[2][0])); end
 for(int k=0;k<24;k++) if(b[k]) v[k] <= k>0?v[k-1]^a[k]:a[0]; end else begin m[(i0%3)][(i2<3?i2:1)] <= 8'(a+b); end
 v[5+:5] <= 5'(a);
 for(int k=2;k>=0;k--) t[(i0<3?i0:0)][k] <= 8'(b>>k)^8'(t[(i0<3?i0:2)][2-k]); end
logic [7:0] n [3][3]; always_ff @(posedge clk) if(c0) n[(i0<3?i0:2)][0]<=8'(a>>0); always_ff @(posedge clk) if(c1) n[(i2%3)][1]<=8'(a>>1); always_ff @(posedge clk) if(c2) n[(i2%3)][2]<=8'(a>>2);
 assign o4=n[(i2<3?i2:1)][(i2%3)];
 assign o1=v; assign o2=t; assign o3=m[(i0<3?i0:1)][(i2<3?i2:2)];
endmodule
