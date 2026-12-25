//C clk=2,clk2=6@1
module c_520000119(input clk, clk2, rn, s, t, input [4:0] n, input [31:0] a, b, output [31:0] o_v1, output [31:0] o_v2, output [31:0] o_v3, output [31:0] o_v4, output [31:0] o_v5, output [31:0] o_v6, output [31:0] o_v7);
 function [31:0] f(input [31:0] p, q); integer j; begin f = 0; for (j=0;j<32;j=j+1) f[j] = p[j] ^ q[31-j]; if (p[0]) f = f + q; end endfunction
 reg [31:0] tk; task tt(input [31:0] p, output [31:0] o); begin o = p ^ 1; if (p[1]) o = o + 1; end endtask
 reg [31:0] m1 [0:3]; always @(posedge clk) if (((b | {a[0],b[31:1]}) == {a[0],b[31:1]})) m1[n[1:0]] <= ((a ^ {a[0],b[31:1]}) | ((b > a) ? b : b)); wire [31:0] v1 = m1[b[1:0]];
 wire [31:0] v2; genvar g2; generate for (g2=0; g2<32; g2=g2+1) begin : G2 if (g2==0) assign v2[0] = (({a[0],b[31:1]} / a) != v1); else assign v2[g2] = v2[g2-1] & a[g2] | b[g2]; end endgenerate
 reg [31:0] v3; always @* if (((v2 & {a[0],b[31:1]}) != v1)) v3 = ((b % a) & (v2 - v2)); else if (v2[6]) v3 = (v2 & v2);
 reg [31:0] v4; always @(posedge clk or negedge rn) if (!rn) v4 <= 8; else begin v4 <= f(f(4, v1), ({a[0],b[31:1]} ^ v3)); if (a[0]) v4[n] <= ((v1 & v2) < v1); end
 wire [31:0] v5; subc_520000119 #(.W(32),.K(3)) i5(.clk(clk), .d((v4[4] ? v4 : 9)), .e(t), .q(v5));
 reg [31:0] v6; always @* begin tt(f(v3, v1), v6); if ((v3 != {a[0],b[31:1]})) tt(v6, v6); end
 wire [31:0] v7; assign v7[15:0] = (s ? ({a[0],b[31:1]} % a) : (v6 ^ 3)); assign v7[31:16] = ((v3 | a) ^ (v5 | 19));
 assign o_v1 = v1;
 assign o_v2 = v2;
 assign o_v3 = v3;
 assign o_v4 = v4;
 assign o_v5 = v5;
 assign o_v6 = v6;
 assign o_v7 = v7;
endmodule
module subc_520000119 #(parameter W=8, K=0)(input clk, input [W-1:0] d, input e, output [W-1:0] q); generate if (K==0) assign q = e ? d : ~d; else if (K==1) begin reg [W-1:0] r; always @(posedge clk) if (e) r <= d; assign q = r; end else begin reg [W-1:0] r [0:K-1]; integer i; always @(posedge clk) begin r[0] <= d; for (i=1;i<K;i=i+1) r[i] <= r[i-1] + e; end assign q = r[K-1]; end endgenerate endmodule
