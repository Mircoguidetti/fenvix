//C clk=2,clk2=6@1
module c_520000006(input clk, clk2, rn, s, t, input [1:0] n, input [3:0] a, b, output [3:0] o_v1, output [3:0] o_u1, output [3:0] o_v2, output [3:0] o_u2, output [3:0] o_v3, output [3:0] o_v4, output [3:0] o_v5, output [3:0] o_v6, output [3:0] o_u6, output [3:0] o_v7, output [3:0] o_v8, output [3:0] o_v9, output [3:0] o_u9);
 function [3:0] f(input [3:0] p, q); integer j; begin f = 0; for (j=0;j<4;j=j+1) f[j] = p[j] & q[3-j]; if (p[0]) f = f + q; end endfunction
 reg [3:0] tk; task tt(input [3:0] p, output [3:0] o); begin o = p ^ 1; if (p[1]) o = o + 1; end endtask
 reg [3:0] v1, u1; always @(posedge clk) v1 <= f(({a[0],b[3:1]} & {a[0],b[3:1]}), (b ^ a)); always @(posedge clk) u1 <= f(({a[0],b[3:1]} & {a[0],b[3:1]}), (b ^ a));
 reg [3:0] v2, u2; always @(posedge clk2) v2 <= (({a[0],b[3:1]} + 3) ^ f(v1, 11)); always @(posedge clk2) u2 <= (({a[0],b[3:1]} + 3) ^ f(v1, 11));
 reg [3:0] v3; always @* if (({a[1:0], a[3:2]} > u2)) v3 = ((u1 ^ v2) - (((u2 | b) != u2) ? v1 : b)); else if (({b[1:0], b[3:2]} < v2)) v3 = (u1 | u1);
 reg [3:0] v4; always @* if (s) v4 = v3; else if (v2[0]) v4 = a;
 reg [3:0] m5 [0:3]; always @(posedge clk) if (((~a) != u1)) m5[n[1:0]] <= ((u1 + b) - (v3 | v4)); wire [3:0] v5 = m5[b[1:0]];
 reg [3:0] v6, u6; always @(posedge clk2) begin u6 = (((v1 & 1) != {a[0],b[3:1]}) ? v4 : (u2 << n[1:0])); if (v2[0]) u6 = u6 + (u1 - v3); v6 <= u6 ^ v6; end
 wire [3:0] v7; genvar g7; generate for (g7=0; g7<4; g7=g7+1) begin : G7 assign v7[g7] = a[g7] ^ b[3-g7]; end endgenerate
 reg [3:0] v8; always @(posedge clk2 or negedge rn) if (!rn) v8 <= 7; else begin v8 <= (v2[0] ? (14 >> n[1:0]) : (v7 & v5)); if (s) v8[n] <= (v6 > v6); end
 reg [3:0] v9, u9; always @(negedge clk) v9 <= ((v1 | u1) - (a | u1)); always @(negedge clk) u9 <= ((v1 | u1) - (a | u1));
 assign o_v1 = v1;
 assign o_u1 = u1;
 assign o_v2 = v2;
 assign o_u2 = u2;
 assign o_v3 = v3;
 assign o_v4 = v4;
 assign o_v5 = v5;
 assign o_v6 = v6;
 assign o_u6 = u6;
 assign o_v7 = v7;
 assign o_v8 = v8;
 assign o_v9 = v9;
 assign o_u9 = u9;
endmodule
module subc_520000006 #(parameter W=8, K=0)(input clk, input [W-1:0] d, input e, output [W-1:0] q); generate if (K==0) assign q = e ? d : ~d; else if (K==1) begin reg [W-1:0] r; always @(posedge clk) if (e) r <= d; assign q = r; end else begin reg [W-1:0] r [0:K-1]; integer i; always @(posedge clk) begin r[0] <= d; for (i=1;i<K;i=i+1) r[i] <= r[i-1] + e; end assign q = r[K-1]; end endgenerate endmodule
