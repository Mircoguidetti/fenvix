//C clk=2,clk2=6@1
module c_520000213(input clk, clk2, rn, s, t, input [4:0] n, input [31:0] a, b, output [31:0] o_v1, output [31:0] o_v2, output [31:0] o_u2, output [31:0] o_v3, output [31:0] o_v4, output [31:0] o_u4, output [31:0] o_v5, output [31:0] o_u5, output [31:0] o_v6, output [31:0] o_v7, output [31:0] o_v8);
 function [31:0] f(input [31:0] p, q); integer j; begin f = 0; for (j=0;j<32;j=j+1) f[j] = p[j] | q[31-j];  end endfunction
 reg [31:0] tk; task tt(input [31:0] p, output [31:0] o); begin o = p ^ 4; if (p[1]) o = o + 1; end endtask
 reg [31:0] m1 [0:3]; always @(posedge clk) if (t) m1[n[1:0]] <= (({a[0],b[31:1]} == b) ? 11 : f(a, a)); wire [31:0] v1 = m1[b[1:0]];
 wire [31:0] v2 = (((v1 ^ b) < 2) ? {a[0],b[31:1]} : (b - b)); wire [31:0] u2 = (((v1 ^ b) < 2) ? {a[0],b[31:1]} : (b - b));
 reg [31:0] v3; always @(posedge clk2 or negedge rn) if (!rn) v3 <= 8; else begin v3 <= f((14 ^ v2), (10 >> n[1:0])); if (b[1]) v3[n] <= v1[16]; end
 wire [31:0] v4 = ({b[15:0], b[31:16]} | (v1 >> 2)); wire [31:0] u4 = ({b[15:0], b[31:16]} | (v1 >> 2));
 wire [31:0] v5 = ((u2 >> 2) >> 2); wire [31:0] u5 = ((u2 >> 2) >> 2);
 reg [31:0] v6, u6; always @(posedge clk) begin u6 = v4; if (v1[16]) u6 = u6 + f(v1, v4); v6 <= u6 + v6; end
 reg [31:0] v7; always @* if (((v5 | v1) > v1)) v7 = ((~u5) << 1); else if (((v6 - u2) < u4)) v7 = (({b[15:0], a[31:16]} == u4) ? v4 : v4);
 reg [31:0] v8; always @(posedge clk or negedge rn) if (!rn) v8 <= 6; else begin v8 <= ((v2[17] ? v3 : u4) >> n[1:0]); if (b[1]) v8[n] <= v3[24]; end
 assign o_v1 = v1;
 assign o_v2 = v2;
 assign o_u2 = u2;
 assign o_v3 = v3;
 assign o_v4 = v4;
 assign o_u4 = u4;
 assign o_v5 = v5;
 assign o_u5 = u5;
 assign o_v6 = v6;
 assign o_v7 = v7;
 assign o_v8 = v8;
endmodule
module subc_520000213 #(parameter W=8, K=0)(input clk, input [W-1:0] d, input e, output [W-1:0] q); generate if (K==0) assign q = e ? d : ~d; else if (K==1) begin reg [W-1:0] r; always @(posedge clk) if (e) r <= d; assign q = r; end else begin reg [W-1:0] r [0:K-1]; integer i; always @(posedge clk) begin r[0] <= d; for (i=1;i<K;i=i+1) r[i] <= r[i-1] + e; end assign q = r[K-1]; end endgenerate endmodule
