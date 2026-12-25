//C clk=2,clk2=6@1
module c_520000156(input clk, clk2, rn, s, t, input [1:0] n, input [3:0] a, b, output [3:0] o_v1, output [3:0] o_v2, output [3:0] o_u2, output [3:0] o_v3, output [3:0] o_v4, output [3:0] o_v5, output [3:0] o_v6, output [3:0] o_v7, output [3:0] o_v8, output [3:0] o_v9);
 function [3:0] f(input [3:0] p, q); integer j; begin f = 0; for (j=0;j<4;j=j+1) f[j] = p[j] | q[3-j]; f = f ^ (p >> 1); end endfunction
 reg [3:0] tk; task tt(input [3:0] p, output [3:0] o); begin o = p ^ 3; if (p[1]) o = o + 1; end endtask
 wire [3:0] v1; assign v1[1:0] = (({a[0],b[3:1]} ^ b) << n); assign v1[3:2] = {a[1:0], a[3:2]};
 wire [3:0] v2 = ((~{a[0],b[3:1]}) << n[1:0]); wire [3:0] u2 = ((~{a[0],b[3:1]}) << n[1:0]);
 reg [3:0] v3; always @* begin tt((v2[2] ? v1 : a), v3); if ((u2 < b)) tt(v3, v3); end
 reg [3:0] m4 [0:3]; always @(posedge clk) if (({b[1:0], b[3:2]} < v1)) m4[n[1:0]] <= (u2 ^ (v1 ^ u2)); wire [3:0] v4 = m4[b[1:0]];
 reg [3:0] v5; always_latch if (v1[1]) v5 = (v4 + (6 & {a[0],b[3:1]}));
 wire [3:0] v6; genvar g6; generate for (g6=0; g6<4; g6=g6+1) begin : G6 reg q; always @(posedge clk) q <= b[g6] ^ s; assign v6[g6] = q; end endgenerate
 reg [3:0] v7; always @(posedge clk or negedge rn) if (!rn) v7 <= 3; else begin v7 <= f(f(v4, {a[0],b[3:1]}), {a[1:0], b[3:2]}); if (v2[2]) v7[n] <= (u2 != v6); end
 reg [3:0] v8; always @(negedge clk or negedge rn) if (!rn) v8 <= 2; else begin v8 <= (~v2); if (((~a) > u2)) v8[n] <= v3[2]; end
 wire [3:0] v9; assign v9[1:0] = f((u2 & v5), f(v1, v2)); assign v9[3:2] = ((({a[0],b[3:1]} != v3) ? b : v2) | v5);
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
module subc_520000156 #(parameter W=8, K=0)(input clk, input [W-1:0] d, input e, output [W-1:0] q); generate if (K==0) assign q = e ? d : ~d; else if (K==1) begin reg [W-1:0] r; always @(posedge clk) if (e) r <= d; assign q = r; end else begin reg [W-1:0] r [0:K-1]; integer i; always @(posedge clk) begin r[0] <= d; for (i=1;i<K;i=i+1) r[i] <= r[i-1] + e; end assign q = r[K-1]; end endgenerate endmodule
