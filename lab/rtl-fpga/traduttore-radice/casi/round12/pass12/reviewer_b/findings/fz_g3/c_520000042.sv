//C clk=2,clk2=6@1
module c_520000042(input clk, clk2, rn, s, t, input [4:0] n, input [31:0] a, b, output [31:0] o_v1, output [31:0] o_v2, output [31:0] o_u2, output [31:0] o_v3, output [31:0] o_v4, output [31:0] o_v5, output [31:0] o_v6, output [31:0] o_v7, output [31:0] o_v8);
 function [31:0] f(input [31:0] p, q); integer j; begin f = 0; for (j=0;j<32;j=j+1) f[j] = p[j] | q[31-j]; if (p[0]) f = f + q; end endfunction
 reg [31:0] tk; task tt(input [31:0] p, output [31:0] o); begin o = p ^ 6; if (p[1]) o = o + 1; end endtask
 reg [31:0] v1; always @* begin v1 = ((~3) & f(14, b)); if (a[0]) v1[15:0] = a; v1[n] = ((b + b) == {a[0],b[31:1]}); end
 reg [31:0] v2, u2; always @(posedge clk) v2 <= (((v1 ^ a) != b) ? a : (v1 ^ v1)); always @(posedge clk) u2 <= (((v1 ^ a) != b) ? a : (v1 ^ v1));
 reg [31:0] m3 [0:3]; always @(posedge clk) if (((12 + v1) != a)) m3[n[1:0]] <= f((b + 5), a); wire [31:0] v3 = m3[a[1:0]];
 reg [31:0] v4; always @* begin tt(v3, v4); if (((a & v1) != 10)) tt(v4, v4); end
 wire [31:0] v5; subc_520000042 #(.W(32),.K(1)) i5(.clk(clk2), .d((v2 + v1)), .e(t), .q(v5));
 reg [31:0] v6; always @* begin tt((v4 - v4), v6); if (a[0]) tt(v6, v6); end
 reg [31:0] v7; always @* begin v7 = v5; if (((~a) > v5)) v7[15:0] = {a[15:0], b[31:16]}; v7[n] = v4[13]; end
 wire [31:0] v8; assign v8[15:0] = (f(u2, v1) % 3); assign v8[31:16] = ((v6 | v7) << n);
 assign o_v1 = v1;
 assign o_v2 = v2;
 assign o_u2 = u2;
 assign o_v3 = v3;
 assign o_v4 = v4;
 assign o_v5 = v5;
 assign o_v6 = v6;
 assign o_v7 = v7;
 assign o_v8 = v8;
endmodule
module subc_520000042 #(parameter W=8, K=0)(input clk, input [W-1:0] d, input e, output [W-1:0] q); generate if (K==0) assign q = e ? d : ~d; else if (K==1) begin reg [W-1:0] r; always @(posedge clk) if (e) r <= d; assign q = r; end else begin reg [W-1:0] r [0:K-1]; integer i; always @(posedge clk) begin r[0] <= d; for (i=1;i<K;i=i+1) r[i] <= r[i-1] + e; end assign q = r[K-1]; end endgenerate endmodule
