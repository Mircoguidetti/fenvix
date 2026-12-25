//C clk=2,clk2=6@1
module c_520000131(input clk, clk2, rn, s, t, input [2:0] n, input [7:0] a, b, output [7:0] o_v1, output [7:0] o_u1, output [7:0] o_v2, output [7:0] o_v3, output [7:0] o_v4, output [7:0] o_v5, output [7:0] o_u5, output [7:0] o_v6);
 function [7:0] f(input [7:0] p, q); integer j; begin f = 0; for (j=0;j<8;j=j+1) f[j] = p[j] & q[7-j]; f = f ^ (p >> 1); end endfunction
 reg [7:0] tk; task tt(input [7:0] p, output [7:0] o); begin o = p ^ 6; if (p[1]) o = o + 1; end endtask
 reg [7:0] v1, u1; always @(posedge clk2) v1 <= (({a[0],b[7:1]} < b) ? ((b == a) ? a : b) : (a ^ a)); always @(posedge clk2) u1 <= (({a[0],b[7:1]} < b) ? ((b == a) ? a : b) : (a ^ a));
 wire [7:0] v2; assign v2[3:0] = v1; assign v2[7:4] = f(u1, (v1 - u1));
 reg [7:0] v3; always_latch if (s) v3 = f(({a[0],b[7:1]} + u1), (u1 | v1));
 wire [7:0] v4; genvar g4; generate for (g4=0; g4<8; g4=g4+1) begin : G4 assign v4[g4] = v3[g4] ^ b[7-g4]; end endgenerate
 reg [7:0] v5, u5; always @(posedge clk) begin u5 = f((v3 % 3), ((4 < u1) ? u1 : a));  v5 <= u5 & v5; end
 reg [7:0] v6; always @* if (v5[5]) v6 = f(u5, f(u5, v1)); else if (v1[4]) v6 = (u5 - u1);
 assign o_v1 = v1;
 assign o_u1 = u1;
 assign o_v2 = v2;
 assign o_v3 = v3;
 assign o_v4 = v4;
 assign o_v5 = v5;
 assign o_u5 = u5;
 assign o_v6 = v6;
endmodule
module subc_520000131 #(parameter W=8, K=0)(input clk, input [W-1:0] d, input e, output [W-1:0] q); generate if (K==0) assign q = e ? d : ~d; else if (K==1) begin reg [W-1:0] r; always @(posedge clk) if (e) r <= d; assign q = r; end else begin reg [W-1:0] r [0:K-1]; integer i; always @(posedge clk) begin r[0] <= d; for (i=1;i<K;i=i+1) r[i] <= r[i-1] + e; end assign q = r[K-1]; end endgenerate endmodule
