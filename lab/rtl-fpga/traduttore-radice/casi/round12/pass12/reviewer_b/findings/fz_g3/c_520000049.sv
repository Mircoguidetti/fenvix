//C clk=2,clk2=6@1
module c_520000049(input clk, clk2, rn, s, t, input [1:0] n, input [3:0] a, b, output [3:0] o_v1, output [3:0] o_v2, output [3:0] o_v3, output [3:0] o_v4, output [3:0] o_v5, output [3:0] o_v6, output [3:0] o_v7, output [3:0] o_v8);
 function [3:0] f(input [3:0] p, q); integer j; begin f = 0; for (j=0;j<4;j=j+1) f[j] = p[j] | q[3-j]; f = f ^ (p >> 1); end endfunction
 reg [3:0] tk; task tt(input [3:0] p, output [3:0] o); begin o = p ^ 3; if (p[1]) o = o + 1; end endtask
 wire [3:0] v1; assign v1[1:0] = (f(b, a) & ((({a[0],b[3:1]} - b) > {a[0],b[3:1]}) ? {a[0],b[3:1]} : a)); assign v1[3:2] = ({a[1:0], b[3:2]} - f({a[0],b[3:1]}, {a[0],b[3:1]}));
 reg [3:0] v2; always @(negedge clk or negedge rn) if (!rn) v2 <= 1; else begin v2 <= f((a % a), {a[0],b[3:1]}); if ((f({a[0],b[3:1]}, v1) < {a[0],b[3:1]})) v2[n] <= v1[3]; end
 reg [3:0] v3; always @(negedge clk or negedge rn) if (!rn) v3 <= 1; else begin v3 <= v1; if (t) v3[n] <= ((11 % a) > 12); end
 wire [3:0] v4; subc_520000049 #(.W(4),.K(0)) i4(.clk(clk), .d((v2 >> n)), .e(s), .q(v4));
 wire [3:0] v5; genvar g5; generate for (g5=0; g5<4; g5=g5+1) begin : G5 reg q; always @(posedge clk) q <= a[g5] ^ s; assign v5[g5] = q; end endgenerate
 reg [3:0] v6; always @* begin v6 = a; if (b[1]) v6[1:0] = (v3 & v4); v6[n] = v1[3]; end
 reg [3:0] m7 [0:3]; always @(posedge clk) if (v4[1]) m7[n[1:0]] <= f(v4, (v3 | 17)); wire [3:0] v7 = m7[b[1:0]];
 reg [3:0] v8; always_latch if (v3[0]) v8 = ((v7 + v3) << n[1:0]);
 assign o_v1 = v1;
 assign o_v2 = v2;
 assign o_v3 = v3;
 assign o_v4 = v4;
 assign o_v5 = v5;
 assign o_v6 = v6;
 assign o_v7 = v7;
 assign o_v8 = v8;
endmodule
module subc_520000049 #(parameter W=8, K=0)(input clk, input [W-1:0] d, input e, output [W-1:0] q); generate if (K==0) assign q = e ? d : ~d; else if (K==1) begin reg [W-1:0] r; always @(posedge clk) if (e) r <= d; assign q = r; end else begin reg [W-1:0] r [0:K-1]; integer i; always @(posedge clk) begin r[0] <= d; for (i=1;i<K;i=i+1) r[i] <= r[i-1] + e; end assign q = r[K-1]; end endgenerate endmodule
