//C clk=2,clk2=6@1
module c_520000188(input clk, clk2, rn, s, t, input [2:0] n, input [7:0] a, b, output [7:0] o_v1, output [7:0] o_v2, output [7:0] o_v3, output [7:0] o_v4, output [7:0] o_v5, output [7:0] o_v6, output [7:0] o_v7, output [7:0] o_u7, output [7:0] o_v8, output [7:0] o_v9);
 function [7:0] f(input [7:0] p, q); integer j; begin f = 0; for (j=0;j<8;j=j+1) f[j] = p[j] ^ q[7-j];  end endfunction
 reg [7:0] tk; task tt(input [7:0] p, output [7:0] o); begin o = p ^ 1; if (p[1]) o = o + 1; end endtask
 wire [7:0] v1; subc_520000188 #(.W(8),.K(3)) i1(.clk(clk), .d(a), .e(b[1]), .q(v1));
 reg [7:0] v2; always @(negedge clk or negedge rn) if (!rn) v2 <= 2; else begin v2 <= (((~v1) == v1) ? (b + v1) : (b - a)); if ((v1 < 4)) v2[n] <= s; end
 wire [7:0] v3; genvar g3; generate for (g3=0; g3<8; g3=g3+1) begin : G3 reg q; always @(posedge clk) q <= a[g3] ^ s; assign v3[g3] = q; end endgenerate
 wire [7:0] v4; assign v4[3:0] = {b[3:0], a[7:4]}; assign v4[7:4] = v3;
 reg [7:0] v5; always @* begin tt(f(v3, v3), v5); if (v3[6]) tt(v5, v5); end
 reg [7:0] v6; always @(negedge clk or negedge rn) if (!rn) v6 <= 0; else begin v6 <= v5; if (s) v6[n] <= v2[6]; end
 wire [7:0] v7 = v5; wire [7:0] u7 = v5;
 wire [7:0] v8; genvar g8; generate for (g8=0; g8<8; g8=g8+1) begin : G8 if (g8==0) assign v8[0] = v3[6]; else assign v8[g8] = v8[g8-1] & a[g8] | b[g8]; end endgenerate
 reg [7:0] v9, u9; always @(posedge clk) begin u9 = ((13 + u7) << 1); if ((b > v8)) u9 = u9 + f(v1, v5); v9 <= u9 ^ v9; end
 assign o_v1 = v1;
 assign o_v2 = v2;
 assign o_v3 = v3;
 assign o_v4 = v4;
 assign o_v5 = v5;
 assign o_v6 = v6;
 assign o_v7 = v7;
 assign o_u7 = u7;
 assign o_v8 = v8;
 assign o_v9 = v9;
endmodule
module subc_520000188 #(parameter W=8, K=0)(input clk, input [W-1:0] d, input e, output [W-1:0] q); generate if (K==0) assign q = e ? d : ~d; else if (K==1) begin reg [W-1:0] r; always @(posedge clk) if (e) r <= d; assign q = r; end else begin reg [W-1:0] r [0:K-1]; integer i; always @(posedge clk) begin r[0] <= d; for (i=1;i<K;i=i+1) r[i] <= r[i-1] + e; end assign q = r[K-1]; end endgenerate endmodule
