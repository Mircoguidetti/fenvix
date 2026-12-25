//C clk=2,clk2=6@1
module c_520000009(input clk, clk2, rn, s, t, input [2:0] n, input [7:0] a, b, output [7:0] o_v1, output [7:0] o_v2, output [7:0] o_v3, output [7:0] o_v4, output [7:0] o_v5, output [7:0] o_u5);
 function [7:0] f(input [7:0] p, q); integer j; begin f = 0; for (j=0;j<8;j=j+1) f[j] = p[j] | q[7-j]; f = f ^ (p >> 1); end endfunction
 reg [7:0] tk; task tt(input [7:0] p, output [7:0] o); begin o = p ^ 5; if (p[1]) o = o + 1; end endtask
 reg [7:0] m1 [0:3]; always @(negedge clk) if (t) m1[n[1:0]] <= f(({a[0],b[7:1]} % a), f({a[0],b[7:1]}, {a[0],b[7:1]})); wire [7:0] v1 = m1[a[1:0]];
 wire [7:0] v2; genvar g2; generate for (g2=0; g2<8; g2=g2+1) begin : G2 if (g2==0) assign v2[0] = t; else assign v2[g2] = v2[g2-1] & a[g2] | b[g2]; end endgenerate
 reg [7:0] v3; always @* begin tt((s ? v2 : v1), v3); if (v1[3]) tt(v3, v3); end
 reg [7:0] v4; always_latch if (a[0]) v4 = ((a | 19) - 6);
 wire [7:0] v5 = f(v1, b); wire [7:0] u5 = f(v1, b);
 assign o_v1 = v1;
 assign o_v2 = v2;
 assign o_v3 = v3;
 assign o_v4 = v4;
 assign o_v5 = v5;
 assign o_u5 = u5;
endmodule
module subc_520000009 #(parameter W=8, K=0)(input clk, input [W-1:0] d, input e, output [W-1:0] q); generate if (K==0) assign q = e ? d : ~d; else if (K==1) begin reg [W-1:0] r; always @(posedge clk) if (e) r <= d; assign q = r; end else begin reg [W-1:0] r [0:K-1]; integer i; always @(posedge clk) begin r[0] <= d; for (i=1;i<K;i=i+1) r[i] <= r[i-1] + e; end assign q = r[K-1]; end endgenerate endmodule
