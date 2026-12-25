//C clk=2,clk2=6@1
module c_520000180(input clk, clk2, rn, s, t, input [4:0] n, input [39:0] a, b, output [39:0] o_v1, output [39:0] o_v2, output [39:0] o_v3, output [39:0] o_u3, output [39:0] o_v4, output [39:0] o_v5, output [39:0] o_v6, output [39:0] o_v7, output [39:0] o_v8);
 function [39:0] f(input [39:0] p, q); integer j; begin f = 0; for (j=0;j<40;j=j+1) f[j] = p[j] & q[39-j]; if (p[0]) f = f + q; end endfunction
 reg [39:0] tk; task tt(input [39:0] p, output [39:0] o); begin o = p ^ 1; if (p[1]) o = o + 1; end endtask
 reg [39:0] v1; always @(posedge clk or negedge rn) if (!rn) v1 <= 1; else begin v1 <= a; if (b[1]) v1[n] <= s; end
 reg [39:0] m2 [0:3]; always @(posedge clk) if ((f(10, a) < v1)) m2[n[1:0]] <= f((v1 << 1), f({a[0],b[39:1]}, a)); wire [39:0] v2 = m2[a[1:0]];
 reg [39:0] v3, u3; always @(posedge clk) begin u3 = f((v1 + v2), f(v2, a)); if (((a - v1) == a)) u3 = u3 + f(v2, a); v3 <= u3 & v3; end
 reg [39:0] m4 [0:3]; always @(posedge clk) if (t) m4[n[1:0]] <= v3; wire [39:0] v4 = m4[b[1:0]];
 reg [39:0] m5 [0:3]; always @(posedge clk) if ((f(v1, v1) != v1)) m5[n[1:0]] <= (((~v3) < {a[0],b[39:1]}) ? (v3 + v3) : (a - u3)); wire [39:0] v5 = m5[b[1:0]];
 reg [39:0] v6; always @* if (b[1]) v6 = (~f(b, 12)); else if (v4[1]) v6 = (v1 ^ b);
 reg [39:0] v7; always @* if (((11 << n) != v2)) v7 = (((a % 3) == v3) ? (u3 ^ v1) : ({a[0],b[39:1]} / 3)); else if (((10 - u3) != v1)) v7 = (v5 ^ a);
 wire [39:0] v8; subc_520000180 #(.W(40),.K(1)) i8(.clk(clk), .d((v2 / a)), .e(t), .q(v8));
 assign o_v1 = v1;
 assign o_v2 = v2;
 assign o_v3 = v3;
 assign o_u3 = u3;
 assign o_v4 = v4;
 assign o_v5 = v5;
 assign o_v6 = v6;
 assign o_v7 = v7;
 assign o_v8 = v8;
endmodule
module subc_520000180 #(parameter W=8, K=0)(input clk, input [W-1:0] d, input e, output [W-1:0] q); generate if (K==0) assign q = e ? d : ~d; else if (K==1) begin reg [W-1:0] r; always @(posedge clk) if (e) r <= d; assign q = r; end else begin reg [W-1:0] r [0:K-1]; integer i; always @(posedge clk) begin r[0] <= d; for (i=1;i<K;i=i+1) r[i] <= r[i-1] + e; end assign q = r[K-1]; end endgenerate endmodule
