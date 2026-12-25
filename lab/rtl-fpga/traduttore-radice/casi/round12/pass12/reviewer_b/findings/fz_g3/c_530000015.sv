//C clk=2,clk2=6@1
module c_530000015(input clk, clk2, rn, s, t, input [2:0] n, input [7:0] a, b, output [7:0] o_v1, output [7:0] o_v2, output [7:0] o_v3, output [7:0] o_v4, output [7:0] o_u4, output [7:0] o_v5, output [7:0] o_v6);
 function [7:0] f(input [7:0] p, q); integer j; begin f = 0; for (j=0;j<8;j=j+1) f[j] = p[j] | q[7-j]; f = f ^ (p >> 1); end endfunction
 reg [7:0] tk; task tt(input [7:0] p, output [7:0] o); begin o = p ^ 5; if (p[1]) o = o + 1; end endtask
 wire [7:0] v1; genvar g1; generate for (g1=0; g1<8; g1=g1+1) begin : G1 reg q; always @(posedge clk) q <= b[g1] ^ s; assign v1[g1] = q; end endgenerate
 wire [7:0] v2; genvar g2; generate for (g2=0; g2<8; g2=g2+1) begin : G2 assign v2[g2] = v1[g2] ^ a[7-g2]; end endgenerate
 reg [7:0] v3; always @* if (t) v3 = ((s ? v1 : v2) & (((b / 3) == {a[0],b[7:1]}) ? v1 : {a[0],b[7:1]})); else if (((b / b) == 5)) v3 = v1;
 reg [7:0] v4, u4; always @(negedge clk) begin u4 = v2; if (v3[4]) u4 = u4 + (v2 + b); v4 <= u4 ^ v4; end
 reg [7:0] v5; always @* begin tt(u4, v5); if ((10 > b)) tt(v5, v5); end
 wire [7:0] v6; subc_530000015 #(.W(8),.K(2)) i6(.clk(clk), .d(v1), .e(v2[0]), .q(v6));
 assign o_v1 = v1;
 assign o_v2 = v2;
 assign o_v3 = v3;
 assign o_v4 = v4;
 assign o_u4 = u4;
 assign o_v5 = v5;
 assign o_v6 = v6;
endmodule
module subc_530000015 #(parameter W=8, K=0)(input clk, input [W-1:0] d, input e, output [W-1:0] q); generate if (K==0) assign q = e ? d : ~d; else if (K==1) begin reg [W-1:0] r; always @(posedge clk) if (e) r <= d; assign q = r; end else begin reg [W-1:0] r [0:K-1]; integer i; always @(posedge clk) begin r[0] <= d; for (i=1;i<K;i=i+1) r[i] <= r[i-1] + e; end assign q = r[K-1]; end endgenerate endmodule
