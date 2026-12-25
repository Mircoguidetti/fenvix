//C clk=2,clk2=6@1
module c_520000148(input clk, clk2, rn, s, t, input [4:0] n, input [31:0] a, b, output [31:0] o_v1, output [31:0] o_v2, output [31:0] o_v3, output [31:0] o_u3, output [31:0] o_v4, output [31:0] o_v5, output [31:0] o_v6, output [31:0] o_v7, output [31:0] o_v8, output [31:0] o_u8, output [31:0] o_v9);
 function [31:0] f(input [31:0] p, q); integer j; begin f = 0; for (j=0;j<32;j=j+1) f[j] = p[j] ^ q[31-j]; if (p[0]) f = f + q; end endfunction
 reg [31:0] tk; task tt(input [31:0] p, output [31:0] o); begin o = p ^ 4; if (p[1]) o = o + 1; end endtask
 reg [31:0] v1, u1; always @(posedge clk) begin u1 = f((a % b), 10); if (((a ^ {a[0],b[31:1]}) > a)) u1 = u1 + (a + b); v1 <= u1 + v1; end
 wire [31:0] v2; genvar g2; generate for (g2=0; g2<32; g2=g2+1) begin : G2 assign v2[g2] = v1[g2] ^ a[31-g2]; end endgenerate
 reg [31:0] v3, u3; always @(posedge clk) v3 <= (v2 - (v2 ^ v2)); always @(posedge clk) u3 <= (v2 - (v2 ^ v2));
 reg [31:0] v4, u4; always @(negedge clk) begin u4 = ((v3 | b) | (a ^ v1));  v4 <= u4 & v4; end
 reg [31:0] m5 [0:3]; always @(posedge clk2) if (((v4 ^ a) < a)) m5[n[1:0]] <= (t ? (v1 + v4) : (v4 ^ v1)); wire [31:0] v5 = m5[a[1:0]];
 reg [31:0] v6, u6; always @(posedge clk2) begin u6 = (12 ^ (((v1 & v5) > v3) ? v2 : v2));  v6 <= u6 & v6; end
 wire [31:0] v7; assign v7[15:0] = ((v3 | 13) - f(u3, 0)); assign v7[31:16] = ((3 > v2) ? v4 : (6 - v6));
 reg [31:0] v8, u8; always @(posedge clk) begin u8 = ((v1 - v4) + {a[15:0], b[31:16]}); if (((v5 << 1) != v2)) u8 = u8 + (v5 - u3); v8 <= u8 + v8; end
 wire [31:0] v9; genvar g9; generate for (g9=0; g9<32; g9=g9+1) begin : G9 reg q; always @(posedge clk) q <= a[g9] ^ s; assign v9[g9] = q; end endgenerate
 assign o_v1 = v1;
 assign o_v2 = v2;
 assign o_v3 = v3;
 assign o_u3 = u3;
 assign o_v4 = v4;
 assign o_v5 = v5;
 assign o_v6 = v6;
 assign o_v7 = v7;
 assign o_v8 = v8;
 assign o_u8 = u8;
 assign o_v9 = v9;
endmodule
module subc_520000148 #(parameter W=8, K=0)(input clk, input [W-1:0] d, input e, output [W-1:0] q); generate if (K==0) assign q = e ? d : ~d; else if (K==1) begin reg [W-1:0] r; always @(posedge clk) if (e) r <= d; assign q = r; end else begin reg [W-1:0] r [0:K-1]; integer i; always @(posedge clk) begin r[0] <= d; for (i=1;i<K;i=i+1) r[i] <= r[i-1] + e; end assign q = r[K-1]; end endgenerate endmodule
