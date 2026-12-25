//C clk=2,clk2=6@1
module c_520000023(input clk, clk2, rn, s, t, input [1:0] n, input [3:0] a, b, output [3:0] o_v1, output [3:0] o_v2, output [3:0] o_v3, output [3:0] o_v4, output [3:0] o_v5, output [3:0] o_v6, output [3:0] o_v7);
 function [3:0] f(input [3:0] p, q); integer j; begin f = 0; for (j=0;j<4;j=j+1) f[j] = p[j] | q[3-j]; if (p[0]) f = f + q; end endfunction
 reg [3:0] tk; task tt(input [3:0] p, output [3:0] o); begin o = p ^ 1; if (p[1]) o = o + 1; end endtask
 reg [3:0] v1; always @* begin tt(({a[0],b[3:1]} ^ b), v1); if (t) tt(v1, v1); end
 wire [3:0] v2; assign v2[1:0] = {a[0],b[3:1]}; assign v2[3:2] = a;
 reg [3:0] v3; always @* begin v3 = f((19 - v1), (v1 - {a[0],b[3:1]})); if ((18 > {a[0],b[3:1]})) v3[1:0] = (v2 & v1); v3[n] = ((~v2) > 13); end
 reg [3:0] v4; always @(posedge clk2 or negedge rn) if (!rn) v4 <= 1; else begin v4 <= ((v2[0] ? b : v2) & v1); if (v1[3]) v4[n] <= (f(v2, v1) != v1); end
 reg [3:0] v5; always @(negedge clk or negedge rn) if (!rn) v5 <= 8; else begin v5 <= (a[0] ? (v4 | v4) : f(a, v1)); if (((((v4 ^ a) < a) ? v1 : v4) < a)) v5[n] <= (f(v4, v2) != v4); end
 wire [3:0] v6; genvar g6; generate for (g6=0; g6<4; g6=g6+1) begin : G6 if (g6==0) assign v6[0] = t; else assign v6[g6] = v6[g6-1] & a[g6] | b[g6]; end endgenerate
 wire [3:0] v7; genvar g7; generate for (g7=0; g7<4; g7=g7+1) begin : G7 assign v7[g7] = v6[g7] ^ b[3-g7]; end endgenerate
 assign o_v1 = v1;
 assign o_v2 = v2;
 assign o_v3 = v3;
 assign o_v4 = v4;
 assign o_v5 = v5;
 assign o_v6 = v6;
 assign o_v7 = v7;
endmodule
module subc_520000023 #(parameter W=8, K=0)(input clk, input [W-1:0] d, input e, output [W-1:0] q); generate if (K==0) assign q = e ? d : ~d; else if (K==1) begin reg [W-1:0] r; always @(posedge clk) if (e) r <= d; assign q = r; end else begin reg [W-1:0] r [0:K-1]; integer i; always @(posedge clk) begin r[0] <= d; for (i=1;i<K;i=i+1) r[i] <= r[i-1] + e; end assign q = r[K-1]; end endgenerate endmodule
