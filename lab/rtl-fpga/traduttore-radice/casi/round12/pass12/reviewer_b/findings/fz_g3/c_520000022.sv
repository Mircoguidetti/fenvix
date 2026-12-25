//C clk=2,clk2=6@1
module c_520000022(input clk, clk2, rn, s, t, input [3:0] n, input [15:0] a, b, output [15:0] o_v1, output [15:0] o_v2, output [15:0] o_u2, output [15:0] o_v3, output [15:0] o_v4, output [15:0] o_v5, output [15:0] o_u5, output [15:0] o_v6);
 function [15:0] f(input [15:0] p, q); integer j; begin f = 0; for (j=0;j<16;j=j+1) f[j] = p[j] & q[15-j]; f = f ^ (p >> 1); end endfunction
 reg [15:0] tk; task tt(input [15:0] p, output [15:0] o); begin o = p ^ 7; if (p[1]) o = o + 1; end endtask
 wire [15:0] v1; genvar g1; generate for (g1=0; g1<16; g1=g1+1) begin : G1 assign v1[g1] = a[g1] ^ a[15-g1]; end endgenerate
 wire [15:0] v2 = ((a[0] ? a : v1) ^ (a | v1)); wire [15:0] u2 = ((a[0] ? a : v1) ^ (a | v1));
 reg [15:0] v3, u3; always @(posedge clk2) begin u3 = ((a ^ {a[0],b[15:1]}) % 3); if (s) u3 = u3 + ({a[0],b[15:1]} | v1); v3 <= u3 ^ v3; end
 reg [15:0] v4; always @* begin tt(((({a[0],b[15:1]} + v1) == b) ? v1 : v1), v4); if (b[1]) tt(v4, v4); end
 reg [15:0] v5, u5; always @(posedge clk) begin u5 = f(((b > v1) ? u2 : {a[0],b[15:1]}), {b[7:0], b[15:8]});  v5 <= u5 & v5; end
 reg [15:0] v6; always @* begin v6 = ((v5 | v1) % b); if (v5[4]) v6[7:0] = f(v3, u5); v6[n] = ((v5 | u2) == u5); end
 assign o_v1 = v1;
 assign o_v2 = v2;
 assign o_u2 = u2;
 assign o_v3 = v3;
 assign o_v4 = v4;
 assign o_v5 = v5;
 assign o_u5 = u5;
 assign o_v6 = v6;
endmodule
module subc_520000022 #(parameter W=8, K=0)(input clk, input [W-1:0] d, input e, output [W-1:0] q); generate if (K==0) assign q = e ? d : ~d; else if (K==1) begin reg [W-1:0] r; always @(posedge clk) if (e) r <= d; assign q = r; end else begin reg [W-1:0] r [0:K-1]; integer i; always @(posedge clk) begin r[0] <= d; for (i=1;i<K;i=i+1) r[i] <= r[i-1] + e; end assign q = r[K-1]; end endgenerate endmodule
