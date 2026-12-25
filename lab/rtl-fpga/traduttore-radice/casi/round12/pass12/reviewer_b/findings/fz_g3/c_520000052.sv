//C clk=2,clk2=6@1
module c_520000052(input clk, clk2, rn, s, t, input [1:0] n, input [3:0] a, b, output [3:0] o_v1, output [3:0] o_u1, output [3:0] o_v2, output [3:0] o_u2, output [3:0] o_v3, output [3:0] o_v4, output [3:0] o_u4, output [3:0] o_v5, output [3:0] o_v6, output [3:0] o_u6);
 function [3:0] f(input [3:0] p, q); integer j; begin f = 0; for (j=0;j<4;j=j+1) f[j] = p[j] | q[3-j]; f = f ^ (p >> 1); end endfunction
 reg [3:0] tk; task tt(input [3:0] p, output [3:0] o); begin o = p ^ 5; if (p[1]) o = o + 1; end endtask
 reg [3:0] v1, u1; always @(posedge clk2) v1 <= {b[1:0], a[3:2]}; always @(posedge clk2) u1 <= {b[1:0], a[3:2]};
 reg [3:0] v2, u2; always @(posedge clk2) begin u2 = ((9 ^ u1) ^ (u1 | {a[0],b[3:1]})); if ((f(v1, {a[0],b[3:1]}) < u1)) u2 = u2 + {b[1:0], b[3:2]}; v2 <= u2 & v2; end
 wire [3:0] v3; genvar g3; generate for (g3=0; g3<4; g3=g3+1) begin : G3 reg q; always @(posedge clk) q <= a[g3] ^ s; assign v3[g3] = q; end endgenerate
 wire [3:0] v4 = (f(b, v3) + a); wire [3:0] u4 = (f(b, v3) + a);
 reg [3:0] v5; always @(negedge clk or negedge rn) if (!rn) v5 <= 1; else begin v5 <= u2; if (v2[0]) v5[n] <= a[0]; end
 reg [3:0] v6, u6; always @(posedge clk2) v6 <= ((u4 & v5) ^ u2); always @(posedge clk2) u6 <= ((u4 & v5) ^ u2);
 assign o_v1 = v1;
 assign o_u1 = u1;
 assign o_v2 = v2;
 assign o_u2 = u2;
 assign o_v3 = v3;
 assign o_v4 = v4;
 assign o_u4 = u4;
 assign o_v5 = v5;
 assign o_v6 = v6;
 assign o_u6 = u6;
endmodule
module subc_520000052 #(parameter W=8, K=0)(input clk, input [W-1:0] d, input e, output [W-1:0] q); generate if (K==0) assign q = e ? d : ~d; else if (K==1) begin reg [W-1:0] r; always @(posedge clk) if (e) r <= d; assign q = r; end else begin reg [W-1:0] r [0:K-1]; integer i; always @(posedge clk) begin r[0] <= d; for (i=1;i<K;i=i+1) r[i] <= r[i-1] + e; end assign q = r[K-1]; end endgenerate endmodule
