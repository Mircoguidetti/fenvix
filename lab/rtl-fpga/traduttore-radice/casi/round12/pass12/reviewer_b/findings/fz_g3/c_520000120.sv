//C clk=2,clk2=6@1
module c_520000120(input clk, clk2, rn, s, t, input [2:0] n, input [7:0] a, b, output [7:0] o_v1, output [7:0] o_v2, output [7:0] o_v3, output [7:0] o_v4, output [7:0] o_u4, output [7:0] o_v5, output [7:0] o_v6);
 function [7:0] f(input [7:0] p, q); integer j; begin f = 0; for (j=0;j<8;j=j+1) f[j] = p[j] & q[7-j]; if (p[0]) f = f + q; end endfunction
 reg [7:0] tk; task tt(input [7:0] p, output [7:0] o); begin o = p ^ 4; if (p[1]) o = o + 1; end endtask
 wire [7:0] v1; genvar g1; generate for (g1=0; g1<8; g1=g1+1) begin : G1 reg q; always @(posedge clk) q <= b[g1] ^ s; assign v1[g1] = q; end endgenerate
 reg [7:0] v2; always @* begin tt((v1 & {a[0],b[7:1]}), v2); if (b[1]) tt(v2, v2); end
 wire [7:0] v3; genvar g3; generate for (g3=0; g3<8; g3=g3+1) begin : G3 if (g3==0) assign v3[0] = v1[7]; else assign v3[g3] = v3[g3-1] & a[g3] | b[g3]; end endgenerate
 reg [7:0] v4, u4; always @(posedge clk2) v4 <= (f(v1, b) | (v2 ^ v2)); always @(posedge clk2) u4 <= (f(v1, b) | (v2 ^ v2));
 wire [7:0] v5; genvar g5; generate for (g5=0; g5<8; g5=g5+1) begin : G5 assign v5[g5] = a[g5] ^ a[7-g5]; end endgenerate
 reg [7:0] v6, u6; always @(negedge clk) begin u6 = ({a[3:0], a[7:4]} % a); if (({a[3:0], a[7:4]} > v4)) u6 = u6 + (~v2); v6 <= u6 + v6; end
 assign o_v1 = v1;
 assign o_v2 = v2;
 assign o_v3 = v3;
 assign o_v4 = v4;
 assign o_u4 = u4;
 assign o_v5 = v5;
 assign o_v6 = v6;
endmodule
module subc_520000120 #(parameter W=8, K=0)(input clk, input [W-1:0] d, input e, output [W-1:0] q); generate if (K==0) assign q = e ? d : ~d; else if (K==1) begin reg [W-1:0] r; always @(posedge clk) if (e) r <= d; assign q = r; end else begin reg [W-1:0] r [0:K-1]; integer i; always @(posedge clk) begin r[0] <= d; for (i=1;i<K;i=i+1) r[i] <= r[i-1] + e; end assign q = r[K-1]; end endgenerate endmodule
