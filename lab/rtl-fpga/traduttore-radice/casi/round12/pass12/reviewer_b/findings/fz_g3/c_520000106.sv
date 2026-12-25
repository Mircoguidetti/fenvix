//C clk=2,clk2=6@1
module c_520000106(input clk, clk2, rn, s, t, input [2:0] n, input [7:0] a, b, output [7:0] o_v1, output [7:0] o_v2, output [7:0] o_v3, output [7:0] o_v4, output [7:0] o_v5, output [7:0] o_v6, output [7:0] o_v7, output [7:0] o_v8);
 function [7:0] f(input [7:0] p, q); integer j; begin f = 0; for (j=0;j<8;j=j+1) f[j] = p[j] ^ q[7-j];  end endfunction
 reg [7:0] tk; task tt(input [7:0] p, output [7:0] o); begin o = p ^ 2; if (p[1]) o = o + 1; end endtask
 reg [7:0] v1; always @(posedge clk or negedge rn) if (!rn) v1 <= 5; else begin v1 <= ((b / b) - f({a[0],b[7:1]}, b)); if (((b >> 2) != 14)) v1[n] <= ((0 >> 2) > b); end
 reg [7:0] v2, u2; always @(posedge clk) begin u2 = (({a[0],b[7:1]} | {a[0],b[7:1]}) | (b[1] ? {a[0],b[7:1]} : v1)); if (({b[3:0], b[7:4]} != v1)) u2 = u2 + (v1 & a); v2 <= u2 ^ v2; end
 reg [7:0] v3; always @(posedge clk or negedge rn) if (!rn) v3 <= 6; else begin v3 <= (a[0] ? {b[3:0], a[7:4]} : v1); if ((f(v2, a) > v2)) v3[n] <= v1[0]; end
 wire [7:0] v4; assign v4[3:0] = ((a | v2) & (v3 + v3)); assign v4[7:4] = (v2[5] ? v3 : (v2 + {a[0],b[7:1]}));
 wire [7:0] v5; assign v5[3:0] = ((4 | v2) | (v1 ^ 6)); assign v5[7:4] = b;
 reg [7:0] v6; always @* if (((({a[0],b[7:1]} < a) ? v2 : v3) != v1)) v6 = ((b ^ v1) - {b[3:0], a[7:4]}); else if (((a[0] ? v1 : b) < v3)) v6 = (v5 + v4);
 reg [7:0] v7; always_latch if (v6[1]) v7 = ((v3 - 11) + (v6 - v2));
 reg [7:0] v8; always_latch if (v3[3]) v8 = (v2 ^ (v2 ^ v4));
 assign o_v1 = v1;
 assign o_v2 = v2;
 assign o_v3 = v3;
 assign o_v4 = v4;
 assign o_v5 = v5;
 assign o_v6 = v6;
 assign o_v7 = v7;
 assign o_v8 = v8;
endmodule
module subc_520000106 #(parameter W=8, K=0)(input clk, input [W-1:0] d, input e, output [W-1:0] q); generate if (K==0) assign q = e ? d : ~d; else if (K==1) begin reg [W-1:0] r; always @(posedge clk) if (e) r <= d; assign q = r; end else begin reg [W-1:0] r [0:K-1]; integer i; always @(posedge clk) begin r[0] <= d; for (i=1;i<K;i=i+1) r[i] <= r[i-1] + e; end assign q = r[K-1]; end endgenerate endmodule
