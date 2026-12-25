//C clk=2,clk2=6@1
module c_520000136(input clk, clk2, rn, s, t, input [4:0] n, input [31:0] a, b, output [31:0] o_v1, output [31:0] o_v2, output [31:0] o_v3, output [31:0] o_v4, output [31:0] o_v5, output [31:0] o_u5, output [31:0] o_v6, output [31:0] o_v7, output [31:0] o_v8);
 function [31:0] f(input [31:0] p, q); integer j; begin f = 0; for (j=0;j<32;j=j+1) f[j] = p[j] & q[31-j];  end endfunction
 reg [31:0] tk; task tt(input [31:0] p, output [31:0] o); begin o = p ^ 8; if (p[1]) o = o + 1; end endtask
 reg [31:0] v1; always @* begin v1 = ((6 + a) | f({a[0],b[31:1]}, 12)); if ((b < {a[0],b[31:1]})) v1[15:0] = (b << n[1:0]); v1[n] = (({a[0],b[31:1]} & 19) == {a[0],b[31:1]}); end
 reg [31:0] v2; always @(negedge clk or negedge rn) if (!rn) v2 <= 6; else begin v2 <= (s ? (v1 | v1) : (b >> 1)); if (t) v2[n] <= v1[27]; end
 reg [31:0] v3; always @(negedge clk or negedge rn) if (!rn) v3 <= 8; else begin v3 <= ((s ? {a[0],b[31:1]} : a) | (2 & v1)); if ((((f(v2, {a[0],b[31:1]}) != b) ? v1 : b) == v2)) v3[n] <= ((v1 | v1) != v2); end
 reg [31:0] v4; always @* if (s) v4 = 16; else if (((5 & b) > v1)) v4 = (v1 - v2);
 reg [31:0] v5, u5; always @(posedge clk) begin u5 = f(({a[0],b[31:1]} << n), (v1 | v3));  v5 <= u5 & v5; end
 wire [31:0] v6; subc_520000136 #(.W(32),.K(2)) i6(.clk(clk), .d({b[15:0], b[31:16]}), .e(t), .q(v6));
 wire [31:0] v7; genvar g7; generate for (g7=0; g7<32; g7=g7+1) begin : G7 if (g7==0) assign v7[0] = ((14 - v5) == v6); else assign v7[g7] = v7[g7-1] & a[g7] | b[g7]; end endgenerate
 wire [31:0] v8; assign v8[15:0] = (~{a[15:0], a[31:16]}); assign v8[31:16] = ((v4 ^ a) + v1);
 assign o_v1 = v1;
 assign o_v2 = v2;
 assign o_v3 = v3;
 assign o_v4 = v4;
 assign o_v5 = v5;
 assign o_u5 = u5;
 assign o_v6 = v6;
 assign o_v7 = v7;
 assign o_v8 = v8;
endmodule
module subc_520000136 #(parameter W=8, K=0)(input clk, input [W-1:0] d, input e, output [W-1:0] q); generate if (K==0) assign q = e ? d : ~d; else if (K==1) begin reg [W-1:0] r; always @(posedge clk) if (e) r <= d; assign q = r; end else begin reg [W-1:0] r [0:K-1]; integer i; always @(posedge clk) begin r[0] <= d; for (i=1;i<K;i=i+1) r[i] <= r[i-1] + e; end assign q = r[K-1]; end endgenerate endmodule
