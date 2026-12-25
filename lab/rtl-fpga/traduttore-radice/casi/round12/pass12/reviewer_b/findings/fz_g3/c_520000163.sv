//C clk=2,clk2=6@1
module c_520000163(input clk, clk2, rn, s, t, input [1:0] n, input [3:0] a, b, output [3:0] o_v1, output [3:0] o_u1, output [3:0] o_v2, output [3:0] o_v3, output [3:0] o_v4, output [3:0] o_v5, output [3:0] o_u5, output [3:0] o_v6, output [3:0] o_v7);
 function [3:0] f(input [3:0] p, q); integer j; begin f = 0; for (j=0;j<4;j=j+1) f[j] = p[j] ^ q[3-j]; if (p[0]) f = f + q; end endfunction
 reg [3:0] tk; task tt(input [3:0] p, output [3:0] o); begin o = p ^ 2; if (p[1]) o = o + 1; end endtask
 wire [3:0] v1 = ((a % 3) & ({a[0],b[3:1]} % a)); wire [3:0] u1 = ((a % 3) & ({a[0],b[3:1]} % a));
 reg [3:0] v2; always @* begin v2 = ((u1 ^ v1) | (a + v1)); if ((({a[0],b[3:1]} >> 1) == {a[0],b[3:1]})) v2[1:0] = u1; v2[n] = t; end
 reg [3:0] m3 [0:3]; always @(posedge clk2) if (({a[1:0], a[3:2]} > v1)) m3[n[1:0]] <= (u1 & (v2 & 2)); wire [3:0] v3 = m3[a[1:0]];
 reg [3:0] v4; always @(posedge clk or negedge rn) if (!rn) v4 <= 7; else begin v4 <= ({b[1:0], b[3:2]} ^ (12 ^ b)); if ((((f(v3, v2) > b) ? v3 : v2) == v1)) v4[n] <= ((v2 & a) != u1); end
 wire [3:0] v5 = (({a[0],b[3:1]} ^ 4) + (a | u1)); wire [3:0] u5 = (({a[0],b[3:1]} ^ 4) + (a | u1));
 reg [3:0] v6; always @(posedge clk or negedge rn) if (!rn) v6 <= 4; else begin v6 <= ({b[1:0], b[3:2]} >> n); if (((9 ^ u5) > b)) v6[n] <= (f(a, v2) > v4); end
 wire [3:0] v7; genvar g7; generate for (g7=0; g7<4; g7=g7+1) begin : G7 if (g7==0) assign v7[0] = ({a[1:0], a[3:2]} == b); else assign v7[g7] = v7[g7-1] & a[g7] | b[g7]; end endgenerate
 assign o_v1 = v1;
 assign o_u1 = u1;
 assign o_v2 = v2;
 assign o_v3 = v3;
 assign o_v4 = v4;
 assign o_v5 = v5;
 assign o_u5 = u5;
 assign o_v6 = v6;
 assign o_v7 = v7;
endmodule
module subc_520000163 #(parameter W=8, K=0)(input clk, input [W-1:0] d, input e, output [W-1:0] q); generate if (K==0) assign q = e ? d : ~d; else if (K==1) begin reg [W-1:0] r; always @(posedge clk) if (e) r <= d; assign q = r; end else begin reg [W-1:0] r [0:K-1]; integer i; always @(posedge clk) begin r[0] <= d; for (i=1;i<K;i=i+1) r[i] <= r[i-1] + e; end assign q = r[K-1]; end endgenerate endmodule
