//C clk=2,clk2=6@1
module c_520000199(input clk, clk2, rn, s, t, input [1:0] n, input [3:0] a, b, output [3:0] o_v1, output [3:0] o_v2, output [3:0] o_v3, output [3:0] o_v4, output [3:0] o_v5, output [3:0] o_v6, output [3:0] o_v7, output [3:0] o_u7, output [3:0] o_v8);
 function [3:0] f(input [3:0] p, q); integer j; begin f = 0; for (j=0;j<4;j=j+1) f[j] = p[j] & q[3-j]; f = f ^ (p >> 1); end endfunction
 reg [3:0] tk; task tt(input [3:0] p, output [3:0] o); begin o = p ^ 7; if (p[1]) o = o + 1; end endtask
 reg [3:0] m1 [0:3]; always @(posedge clk2) if (b[1]) m1[n[1:0]] <= (t ? (~{a[0],b[3:1]}) : (13 & 1)); wire [3:0] v1 = m1[a[1:0]];
 wire [3:0] v2; genvar g2; generate for (g2=0; g2<4; g2=g2+1) begin : G2 assign v2[g2] = v1[g2] ^ b[3-g2]; end endgenerate
 reg [3:0] v3; always_latch if (v2[3]) v3 = ((a ^ {a[0],b[3:1]}) ^ (~a));
 reg [3:0] v4, u4; always @(posedge clk2) begin u4 = ((v3 - {a[0],b[3:1]}) - {a[1:0], b[3:2]}); if ((({a[0],b[3:1]} % a) != v3)) u4 = u4 + ({a[0],b[3:1]} << 2); v4 <= u4 + v4; end
 reg [3:0] v5; always_latch if (a[0]) v5 = ((v3[0] ? a : v1) & a);
 reg [3:0] m6 [0:3]; always @(posedge clk2) if ((f(v3, 6) < 11)) m6[n[1:0]] <= (v4[3] ? (b << n) : (v3 + v2)); wire [3:0] v6 = m6[b[1:0]];
 reg [3:0] v7, u7; always @(negedge clk) begin u7 = {b[1:0], a[3:2]};  v7 <= u7 ^ v7; end
 reg [3:0] v8, u8; always @(posedge clk) begin u8 = v3; if (a[0]) u8 = u8 + ((f(v4, v5) < v3) ? v7 : v4); v8 <= u8 ^ v8; end
 assign o_v1 = v1;
 assign o_v2 = v2;
 assign o_v3 = v3;
 assign o_v4 = v4;
 assign o_v5 = v5;
 assign o_v6 = v6;
 assign o_v7 = v7;
 assign o_u7 = u7;
 assign o_v8 = v8;
endmodule
module subc_520000199 #(parameter W=8, K=0)(input clk, input [W-1:0] d, input e, output [W-1:0] q); generate if (K==0) assign q = e ? d : ~d; else if (K==1) begin reg [W-1:0] r; always @(posedge clk) if (e) r <= d; assign q = r; end else begin reg [W-1:0] r [0:K-1]; integer i; always @(posedge clk) begin r[0] <= d; for (i=1;i<K;i=i+1) r[i] <= r[i-1] + e; end assign q = r[K-1]; end endgenerate endmodule
