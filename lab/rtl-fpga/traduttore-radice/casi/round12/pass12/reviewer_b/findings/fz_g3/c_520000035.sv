//C clk=2,clk2=6@1
module c_520000035(input clk, clk2, rn, s, t, input [4:0] n, input [39:0] a, b, output [39:0] o_v1, output [39:0] o_v2, output [39:0] o_v3, output [39:0] o_v4, output [39:0] o_v5, output [39:0] o_v6, output [39:0] o_v7);
 function [39:0] f(input [39:0] p, q); integer j; begin f = 0; for (j=0;j<40;j=j+1) f[j] = p[j] | q[39-j]; f = f ^ (p >> 1); end endfunction
 reg [39:0] tk; task tt(input [39:0] p, output [39:0] o); begin o = p ^ 6; if (p[1]) o = o + 1; end endtask
 reg [39:0] v1; always @(posedge clk or negedge rn) if (!rn) v1 <= 2; else begin v1 <= (({a[0],b[39:1]} - b) & f(a, a)); if (a[0]) v1[n] <= ((b + b) != a); end
 wire [39:0] v2; genvar g2; generate for (g2=0; g2<40; g2=g2+1) begin : G2 reg q; always @(posedge clk) q <= b[g2] ^ s; assign v2[g2] = q; end endgenerate
 reg [39:0] v3; always_latch if (v2[8]) v3 = (a[0] ? (v1 / 3) : (b[1] ? b : b));
 reg [39:0] v4; always_latch if (t) v4 = ((1 ^ 4) ^ (a[0] ? v3 : v2));
 wire [39:0] v5; subc_520000035 #(.W(40),.K(3)) i5(.clk(clk), .d(f(b, a)), .e(s), .q(v5));
 wire [39:0] v6; genvar g6; generate for (g6=0; g6<40; g6=g6+1) begin : G6 if (g6==0) assign v6[0] = ((v5 >> 1) != v4); else assign v6[g6] = v6[g6-1] & a[g6] | b[g6]; end endgenerate
 wire [39:0] v7; assign v7[19:0] = 7; assign v7[39:20] = v4;
 assign o_v1 = v1;
 assign o_v2 = v2;
 assign o_v3 = v3;
 assign o_v4 = v4;
 assign o_v5 = v5;
 assign o_v6 = v6;
 assign o_v7 = v7;
endmodule
module subc_520000035 #(parameter W=8, K=0)(input clk, input [W-1:0] d, input e, output [W-1:0] q); generate if (K==0) assign q = e ? d : ~d; else if (K==1) begin reg [W-1:0] r; always @(posedge clk) if (e) r <= d; assign q = r; end else begin reg [W-1:0] r [0:K-1]; integer i; always @(posedge clk) begin r[0] <= d; for (i=1;i<K;i=i+1) r[i] <= r[i-1] + e; end assign q = r[K-1]; end endgenerate endmodule
