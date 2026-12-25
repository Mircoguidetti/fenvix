//C clk=2,clk2=6@1
module c_520000008(input clk, clk2, rn, s, t, input [1:0] n, input [3:0] a, b, output [3:0] o_v1, output [3:0] o_u1, output [3:0] o_v2, output [3:0] o_u2, output [3:0] o_v3, output [3:0] o_v4, output [3:0] o_v5, output [3:0] o_v6, output [3:0] o_v7, output [3:0] o_v8, output [3:0] o_v9);
 function [3:0] f(input [3:0] p, q); integer j; begin f = 0; for (j=0;j<4;j=j+1) f[j] = p[j] ^ q[3-j]; if (p[0]) f = f + q; end endfunction
 reg [3:0] tk; task tt(input [3:0] p, output [3:0] o); begin o = p ^ 8; if (p[1]) o = o + 1; end endtask
 wire [3:0] v1 = {a[1:0], a[3:2]}; wire [3:0] u1 = {a[1:0], a[3:2]};
 reg [3:0] v2, u2; always @(posedge clk) begin u2 = (f(u1, b) + u1); if (s) u2 = u2 + (19 ^ u1); v2 <= u2 ^ v2; end
 reg [3:0] v3, u3; always @(posedge clk) begin u3 = a;  v3 <= u3 ^ v3; end
 reg [3:0] v4; always_latch if (v1[0]) v4 = ((v1 & v1) & u1);
 wire [3:0] v5; genvar g5; generate for (g5=0; g5<4; g5=g5+1) begin : G5 assign v5[g5] = v4[g5] ^ a[3-g5]; end endgenerate
 wire [3:0] v6; assign v6[1:0] = f((u2 >> 2), ({a[0],b[3:1]} | v5)); assign v6[3:2] = (((~a) < u2) ? (~15) : f({a[0],b[3:1]}, 3));
 wire [3:0] v7; assign v7[1:0] = 18; assign v7[3:2] = 8;
 reg [3:0] v8; always @* begin tt((v6 >> n[1:0]), v8); if (t) tt(v8, v8); end
 wire [3:0] v9; genvar g9; generate for (g9=0; g9<4; g9=g9+1) begin : G9 assign v9[g9] = v8[g9] ^ b[3-g9]; end endgenerate
 assign o_v1 = v1;
 assign o_u1 = u1;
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
module subc_520000008 #(parameter W=8, K=0)(input clk, input [W-1:0] d, input e, output [W-1:0] q); generate if (K==0) assign q = e ? d : ~d; else if (K==1) begin reg [W-1:0] r; always @(posedge clk) if (e) r <= d; assign q = r; end else begin reg [W-1:0] r [0:K-1]; integer i; always @(posedge clk) begin r[0] <= d; for (i=1;i<K;i=i+1) r[i] <= r[i-1] + e; end assign q = r[K-1]; end endgenerate endmodule
