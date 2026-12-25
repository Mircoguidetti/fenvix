//C clk=2,clk2=6@1
module c_520000065(input clk, clk2, rn, s, t, input [4:0] n, input [31:0] a, b, output [31:0] o_v1, output [31:0] o_v2, output [31:0] o_v3, output [31:0] o_v4, output [31:0] o_v5, output [31:0] o_v6, output [31:0] o_v7, output [31:0] o_v8, output [31:0] o_u8, output [31:0] o_v9);
 function [31:0] f(input [31:0] p, q); integer j; begin f = 0; for (j=0;j<32;j=j+1) f[j] = p[j] | q[31-j]; f = f ^ (p >> 1); end endfunction
 reg [31:0] tk; task tt(input [31:0] p, output [31:0] o); begin o = p ^ 1; if (p[1]) o = o + 1; end endtask
 reg [31:0] v1; always @(posedge clk or negedge rn) if (!rn) v1 <= 7; else begin v1 <= ((f(b, {a[0],b[31:1]}) != 3) ? {a[0],b[31:1]} : (1 + a)); if (t) v1[n] <= (f(b, b) != b); end
 wire [31:0] v2; genvar g2; generate for (g2=0; g2<32; g2=g2+1) begin : G2 if (g2==0) assign v2[0] = b[1]; else assign v2[g2] = v2[g2-1] & a[g2] | b[g2]; end endgenerate
 reg [31:0] m3 [0:3]; always @(negedge clk) if (s) m3[n[1:0]] <= f((7 | v1), f(v1, v2)); wire [31:0] v3 = m3[b[1:0]];
 reg [31:0] m4 [0:3]; always @(negedge clk) if (v2[24]) m4[n[1:0]] <= v2; wire [31:0] v4 = m4[a[1:0]];
 wire [31:0] v5; assign v5[15:0] = ((v4 | 11) << 2); assign v5[31:16] = f((~v2), (v2 & v4));
 reg [31:0] v6, u6; always @(negedge clk) begin u6 = b;  v6 <= u6 & v6; end
 reg [31:0] v7; always @(posedge clk2 or negedge rn) if (!rn) v7 <= 4; else begin v7 <= (~f(v4, v2)); if ((({a[0],b[31:1]} + v2) == 11)) v7[n] <= v3[13]; end
 wire [31:0] v8 = ((1 - v7) % a); wire [31:0] u8 = ((1 - v7) % a);
 reg [31:0] v9, u9; always @(posedge clk2) begin u9 = ((u8 | b) ^ f(v8, 16)); if (((v7 & u8) != v8)) u9 = u9 + v3; v9 <= u9 & v9; end
 assign o_v1 = v1;
 assign o_v2 = v2;
 assign o_v3 = v3;
 assign o_v4 = v4;
 assign o_v5 = v5;
 assign o_v6 = v6;
 assign o_v7 = v7;
 assign o_v8 = v8;
 assign o_u8 = u8;
 assign o_v9 = v9;
endmodule
module subc_520000065 #(parameter W=8, K=0)(input clk, input [W-1:0] d, input e, output [W-1:0] q); generate if (K==0) assign q = e ? d : ~d; else if (K==1) begin reg [W-1:0] r; always @(posedge clk) if (e) r <= d; assign q = r; end else begin reg [W-1:0] r [0:K-1]; integer i; always @(posedge clk) begin r[0] <= d; for (i=1;i<K;i=i+1) r[i] <= r[i-1] + e; end assign q = r[K-1]; end endgenerate endmodule
