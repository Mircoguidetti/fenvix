//C clk=2,clk2=6@1
module c_520000061(input clk, clk2, rn, s, t, input [3:0] n, input [15:0] a, b, output [15:0] o_v1, output [15:0] o_v2, output [15:0] o_u2, output [15:0] o_v3, output [15:0] o_v4, output [15:0] o_v5, output [15:0] o_v6, output [15:0] o_v7, output [15:0] o_v8, output [15:0] o_v9);
 function [15:0] f(input [15:0] p, q); integer j; begin f = 0; for (j=0;j<16;j=j+1) f[j] = p[j] & q[15-j]; if (p[0]) f = f + q; end endfunction
 reg [15:0] tk; task tt(input [15:0] p, output [15:0] o); begin o = p ^ 6; if (p[1]) o = o + 1; end endtask
 reg [15:0] v1; always @(posedge clk2 or negedge rn) if (!rn) v1 <= 8; else begin v1 <= f(({a[0],b[15:1]} - 18), 6); if (({a[0],b[15:1]} < b)) v1[n] <= t; end
 reg [15:0] v2, u2; always @(posedge clk2) v2 <= v1; always @(posedge clk2) u2 <= v1;
 wire [15:0] v3; genvar g3; generate for (g3=0; g3<16; g3=g3+1) begin : G3 assign v3[g3] = a[g3] ^ b[15-g3]; end endgenerate
 reg [15:0] v4; always @* begin tt((v2 / b), v4); if (v3[1]) tt(v4, v4); end
 reg [15:0] m5 [0:3]; always @(negedge clk) if (t) m5[n[1:0]] <= {a[7:0], a[15:8]}; wire [15:0] v5 = m5[a[1:0]];
 reg [15:0] v6, u6; always @(negedge clk) begin u6 = f((v3 | 16), v1); if (v1[12]) u6 = u6 + (~v1); v6 <= u6 ^ v6; end
 wire [15:0] v7; subc_520000061 #(.W(16),.K(3)) i7(.clk(clk2), .d((a << 1)), .e(t), .q(v7));
 reg [15:0] v8; always @(posedge clk2 or negedge rn) if (!rn) v8 <= 8; else begin v8 <= ({a[7:0], a[15:8]} >> n); if ((f(v2, a) > v5)) v8[n] <= v4[15]; end
 reg [15:0] v9, u9; always @(posedge clk2) begin u9 = ({a[7:0], b[15:8]} & (v5 << 1));  v9 <= u9 & v9; end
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
module subc_520000061 #(parameter W=8, K=0)(input clk, input [W-1:0] d, input e, output [W-1:0] q); generate if (K==0) assign q = e ? d : ~d; else if (K==1) begin reg [W-1:0] r; always @(posedge clk) if (e) r <= d; assign q = r; end else begin reg [W-1:0] r [0:K-1]; integer i; always @(posedge clk) begin r[0] <= d; for (i=1;i<K;i=i+1) r[i] <= r[i-1] + e; end assign q = r[K-1]; end endgenerate endmodule
