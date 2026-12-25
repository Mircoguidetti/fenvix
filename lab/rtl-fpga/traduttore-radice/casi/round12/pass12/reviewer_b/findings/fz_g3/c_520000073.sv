//C clk=2,clk2=6@1
module c_520000073(input clk, clk2, rn, s, t, input [2:0] n, input [7:0] a, b, output [7:0] o_v1, output [7:0] o_v2, output [7:0] o_v3, output [7:0] o_v4, output [7:0] o_v5, output [7:0] o_v6, output [7:0] o_v7, output [7:0] o_u7);
 function [7:0] f(input [7:0] p, q); integer j; begin f = 0; for (j=0;j<8;j=j+1) f[j] = p[j] & q[7-j]; f = f ^ (p >> 1); end endfunction
 reg [7:0] tk; task tt(input [7:0] p, output [7:0] o); begin o = p ^ 7; if (p[1]) o = o + 1; end endtask
 reg [7:0] v1; always @(negedge clk or negedge rn) if (!rn) v1 <= 3; else begin v1 <= (t ? f({a[0],b[7:1]}, {a[0],b[7:1]}) : (((t ? {a[0],b[7:1]} : a) < a) ? b : a)); if (s) v1[n] <= a[0]; end
 reg [7:0] m2 [0:3]; always @(posedge clk) if (s) m2[n[1:0]] <= a; wire [7:0] v2 = m2[a[1:0]];
 reg [7:0] v3; always @* begin v3 = (({a[0],b[7:1]} + v1) - {a[0],b[7:1]}); if ((b > v2)) v3[3:0] = f(v2, v2); v3[n] = (v2 == v1); end
 reg [7:0] v4; always @* if (a[0]) v4 = (v2 & (8 | a)); else if (v2[7]) v4 = (v1 % 3);
 reg [7:0] v5; always @(posedge clk2 or negedge rn) if (!rn) v5 <= 8; else begin v5 <= ((v4 | 0) | {b[3:0], b[7:4]}); if (v1[2]) v5[n] <= v4[0]; end
 reg [7:0] v6; always @* begin v6 = (v5 | (v4 ^ v2)); if ((a == 10)) v6[3:0] = (v5 + v5); v6[n] = (5 > 7); end
 reg [7:0] v7, u7; always @(posedge clk2) begin u7 = v2; if (v3[2]) u7 = u7 + v1; v7 <= u7 ^ v7; end
 assign o_v1 = v1;
 assign o_v2 = v2;
 assign o_v3 = v3;
 assign o_v4 = v4;
 assign o_v5 = v5;
 assign o_v6 = v6;
 assign o_v7 = v7;
 assign o_u7 = u7;
endmodule
module subc_520000073 #(parameter W=8, K=0)(input clk, input [W-1:0] d, input e, output [W-1:0] q); generate if (K==0) assign q = e ? d : ~d; else if (K==1) begin reg [W-1:0] r; always @(posedge clk) if (e) r <= d; assign q = r; end else begin reg [W-1:0] r [0:K-1]; integer i; always @(posedge clk) begin r[0] <= d; for (i=1;i<K;i=i+1) r[i] <= r[i-1] + e; end assign q = r[K-1]; end endgenerate endmodule
