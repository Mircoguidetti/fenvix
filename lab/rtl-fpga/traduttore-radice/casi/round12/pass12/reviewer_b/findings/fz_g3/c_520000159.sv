//C clk=2,clk2=6@1
module c_520000159(input clk, clk2, rn, s, t, input [2:0] n, input [7:0] a, b, output [7:0] o_v1, output [7:0] o_v2, output [7:0] o_v3, output [7:0] o_v4, output [7:0] o_v5, output [7:0] o_u5, output [7:0] o_v6, output [7:0] o_v7, output [7:0] o_v8, output [7:0] o_v9);
 function [7:0] f(input [7:0] p, q); integer j; begin f = 0; for (j=0;j<8;j=j+1) f[j] = p[j] & q[7-j]; if (p[0]) f = f + q; end endfunction
 reg [7:0] tk; task tt(input [7:0] p, output [7:0] o); begin o = p ^ 1; if (p[1]) o = o + 1; end endtask
 reg [7:0] v1; always @* if (b[1]) v1 = (((b == b) ? b : {a[0],b[7:1]}) & (a % a)); else if (b[1]) v1 = (16 % a);
 wire [7:0] v2; subc_520000159 #(.W(8),.K(3)) i2(.clk(clk), .d((v1 << n)), .e(s), .q(v2));
 reg [7:0] v3; always_latch if (v1[6]) v3 = ((v2[5] ? {a[0],b[7:1]} : b) ^ (12 ^ v2));
 wire [7:0] v4; assign v4[3:0] = ((v2 | v2) + (((b >> n) > v1) ? a : v3)); assign v4[7:4] = f((v2 - v1), {a[3:0], b[7:4]});
 wire [7:0] v5 = ((v3 & b) ^ f(b, v2)); wire [7:0] u5 = ((v3 & b) ^ f(b, v2));
 reg [7:0] v6; always @(posedge clk or negedge rn) if (!rn) v6 <= 7; else begin v6 <= (f(v1, b) - 12); if (s) v6[n] <= ((v1 ^ v5) < b); end
 reg [7:0] v7, u7; always @(posedge clk) begin u7 = (f(1, 16) & (v3 | u5));  v7 <= u7 ^ v7; end
 reg [7:0] v8; always_latch if (v3[6]) v8 = (v6[6] ? (v1 / a) : v2);
 wire [7:0] v9; assign v9[3:0] = v8; assign v9[7:4] = v8;
 assign o_v1 = v1;
 assign o_v2 = v2;
 assign o_v3 = v3;
 assign o_v4 = v4;
 assign o_v5 = v5;
 assign o_u5 = u5;
 assign o_v6 = v6;
 assign o_v7 = v7;
 assign o_v8 = v8;
 assign o_v9 = v9;
endmodule
module subc_520000159 #(parameter W=8, K=0)(input clk, input [W-1:0] d, input e, output [W-1:0] q); generate if (K==0) assign q = e ? d : ~d; else if (K==1) begin reg [W-1:0] r; always @(posedge clk) if (e) r <= d; assign q = r; end else begin reg [W-1:0] r [0:K-1]; integer i; always @(posedge clk) begin r[0] <= d; for (i=1;i<K;i=i+1) r[i] <= r[i-1] + e; end assign q = r[K-1]; end endgenerate endmodule
