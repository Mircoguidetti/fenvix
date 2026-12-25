//C clk=2,clk2=6@1
module c_520000080(input clk, clk2, rn, s, t, input [3:0] n, input [15:0] a, b, output [15:0] o_v1, output [15:0] o_v2, output [15:0] o_v3, output [15:0] o_v4, output [15:0] o_v5, output [15:0] o_v6, output [15:0] o_v7, output [15:0] o_u7, output [15:0] o_v8, output [15:0] o_v9);
 function [15:0] f(input [15:0] p, q); integer j; begin f = 0; for (j=0;j<16;j=j+1) f[j] = p[j] | q[15-j]; f = f ^ (p >> 1); end endfunction
 reg [15:0] tk; task tt(input [15:0] p, output [15:0] o); begin o = p ^ 6; if (p[1]) o = o + 1; end endtask
 reg [15:0] v1; always @* begin tt(a, v1); if (a[0]) tt(v1, v1); end
 wire [15:0] v2; subc_520000080 #(.W(16),.K(2)) i2(.clk(clk2), .d({a[7:0], a[15:8]}), .e(s), .q(v2));
 wire [15:0] v3; assign v3[7:0] = ((a & a) << 1); assign v3[15:8] = {a[7:0], a[15:8]};
 wire [15:0] v4; assign v4[7:0] = ((6 - a) << n[1:0]); assign v4[15:8] = ((v1 | {a[0],b[15:1]}) ^ (18 / b));
 reg [15:0] v5; always @* begin tt((v4 + a), v5); if (((v3 << n) < v3)) tt(v5, v5); end
 reg [15:0] v6; always_latch if (v4[15]) v6 = ((v5 - 14) | (v3 ^ v4));
 reg [15:0] v7, u7; always @(posedge clk) begin u7 = ((v2 + v2) ^ {a[7:0], b[15:8]}); if ((f(b, v4) == a)) u7 = u7 + (v3 - v4); v7 <= u7 + v7; end
 reg [15:0] v8; always @* begin v8 = ((((v1 - v1) > v7) ? v3 : v2) | (2 & v2)); if (((v7 ^ v2) < 15)) v8[7:0] = f(9, v7); v8[n] = ((v2 % 3) != v5); end
 reg [15:0] m9 [0:3]; always @(posedge clk) if ((v2 < v4)) m9[n[1:0]] <= (v5[9] ? v2 : (1 | v5)); wire [15:0] v9 = m9[a[1:0]];
 assign o_v1 = v1;
 assign o_v2 = v2;
 assign o_v3 = v3;
 assign o_v4 = v4;
 assign o_v5 = v5;
 assign o_v6 = v6;
 assign o_v7 = v7;
 assign o_u7 = u7;
 assign o_v8 = v8;
 assign o_v9 = v9;
endmodule
module subc_520000080 #(parameter W=8, K=0)(input clk, input [W-1:0] d, input e, output [W-1:0] q); generate if (K==0) assign q = e ? d : ~d; else if (K==1) begin reg [W-1:0] r; always @(posedge clk) if (e) r <= d; assign q = r; end else begin reg [W-1:0] r [0:K-1]; integer i; always @(posedge clk) begin r[0] <= d; for (i=1;i<K;i=i+1) r[i] <= r[i-1] + e; end assign q = r[K-1]; end endgenerate endmodule
