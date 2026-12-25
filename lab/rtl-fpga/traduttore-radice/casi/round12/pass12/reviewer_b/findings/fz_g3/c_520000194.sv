//C clk=2,clk2=6@1
module c_520000194(input clk, clk2, rn, s, t, input [3:0] n, input [15:0] a, b, output [15:0] o_v1, output [15:0] o_v2, output [15:0] o_u2, output [15:0] o_v3, output [15:0] o_v4, output [15:0] o_v5, output [15:0] o_v6, output [15:0] o_v7, output [15:0] o_v8, output [15:0] o_v9);
 function [15:0] f(input [15:0] p, q); integer j; begin f = 0; for (j=0;j<16;j=j+1) f[j] = p[j] ^ q[15-j]; if (p[0]) f = f + q; end endfunction
 reg [15:0] tk; task tt(input [15:0] p, output [15:0] o); begin o = p ^ 2; if (p[1]) o = o + 1; end endtask
 reg [15:0] v1; always_latch if (t) v1 = (s ? (~{a[0],b[15:1]}) : (a >> n));
 reg [15:0] v2, u2; always @(posedge clk) v2 <= f((b[1] ? b : v1), (s ? a : b)); always @(posedge clk) u2 <= f((b[1] ? b : v1), (s ? a : b));
 wire [15:0] v3; assign v3[7:0] = ((v2 + v2) & ({a[0],b[15:1]} ^ v2)); assign v3[15:8] = {a[7:0], b[15:8]};
 reg [15:0] v4, u4; always @(posedge clk) begin u4 = ((0 | v1) ^ (v1 + u2)); if (((u2 >> n) < v3)) u4 = u4 + 1; v4 <= u4 ^ v4; end
 wire [15:0] v5; assign v5[7:0] = ((v1 ^ v3) | (u2 + v1)); assign v5[15:8] = v1;
 reg [15:0] v6; always @* begin tt(v4, v6); if (((19 - b) < v2)) tt(v6, v6); end
 reg [15:0] v7; always @(posedge clk2 or negedge rn) if (!rn) v7 <= 7; else begin v7 <= f((0 << 1), u2); if (((v6 ^ v6) > u2)) v7[n] <= (v4 < v4); end
 reg [15:0] v8; always @(negedge clk or negedge rn) if (!rn) v8 <= 1; else begin v8 <= v3; if ((f(v5, v7) < v5)) v8[n] <= v1[8]; end
 reg [15:0] v9; always @* begin v9 = (v1 & f(v2, b)); if (v2[7]) v9[7:0] = (u2 / 3); v9[n] = a[0]; end
 assign o_v1 = v1;
 assign o_v2 = v2;
 assign o_u2 = u2;
 assign o_v3 = v3;
 assign o_v4 = v4;
 assign o_v5 = v5;
 assign o_v6 = v6;
 assign o_v7 = v7;
 assign o_v8 = v8;
 assign o_v9 = v9;
endmodule
module subc_520000194 #(parameter W=8, K=0)(input clk, input [W-1:0] d, input e, output [W-1:0] q); generate if (K==0) assign q = e ? d : ~d; else if (K==1) begin reg [W-1:0] r; always @(posedge clk) if (e) r <= d; assign q = r; end else begin reg [W-1:0] r [0:K-1]; integer i; always @(posedge clk) begin r[0] <= d; for (i=1;i<K;i=i+1) r[i] <= r[i-1] + e; end assign q = r[K-1]; end endgenerate endmodule
