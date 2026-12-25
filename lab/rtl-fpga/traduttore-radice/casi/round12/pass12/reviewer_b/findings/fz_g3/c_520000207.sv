//C clk=2,clk2=6@1
module c_520000207(input clk, clk2, rn, s, t, input [2:0] n, input [7:0] a, b, output [7:0] o_v1, output [7:0] o_u1, output [7:0] o_v2, output [7:0] o_u2, output [7:0] o_v3, output [7:0] o_u3, output [7:0] o_v4, output [7:0] o_v5, output [7:0] o_v6, output [7:0] o_u6, output [7:0] o_v7);
 function [7:0] f(input [7:0] p, q); integer j; begin f = 0; for (j=0;j<8;j=j+1) f[j] = p[j] & q[7-j]; f = f ^ (p >> 1); end endfunction
 reg [7:0] tk; task tt(input [7:0] p, output [7:0] o); begin o = p ^ 8; if (p[1]) o = o + 1; end endtask
 reg [7:0] v1, u1; always @(posedge clk2) v1 <= f(((f({a[0],b[7:1]}, 19) < {a[0],b[7:1]}) ? {a[0],b[7:1]} : {a[0],b[7:1]}), (b % 3)); always @(posedge clk2) u1 <= f(((f({a[0],b[7:1]}, 19) < {a[0],b[7:1]}) ? {a[0],b[7:1]} : {a[0],b[7:1]}), (b % 3));
 reg [7:0] v2, u2; always @(posedge clk2) begin u2 = f({b[3:0], b[7:4]}, (u1 | u1)); if (t) u2 = u2 + f(v1, 8); v2 <= u2 + v2; end
 wire [7:0] v3 = (f(u2, v1) % a); wire [7:0] u3 = (f(u2, v1) % a);
 reg [7:0] v4; always @* if (((v1 % a) != u3)) v4 = (u2 << n[1:0]); else if (((v2 & v2) == u2)) v4 = v1;
 reg [7:0] v5; always @* begin v5 = v3; if (v3[0]) v5[3:0] = (v4[3] ? v4 : u3); v5[n] = v1[7]; end
 wire [7:0] v6 = ((u1 == v2) ? (v3 + u3) : (13 & v5)); wire [7:0] u6 = ((u1 == v2) ? (v3 + u3) : (13 & v5));
 reg [7:0] m7 [0:3]; always @(posedge clk) if (({b[3:0], b[7:4]} == b)) m7[n[1:0]] <= ((v4 + 7) ^ (v6 & v1)); wire [7:0] v7 = m7[b[1:0]];
 assign o_v1 = v1;
 assign o_u1 = u1;
 assign o_v2 = v2;
 assign o_u2 = u2;
 assign o_v3 = v3;
 assign o_u3 = u3;
 assign o_v4 = v4;
 assign o_v5 = v5;
 assign o_v6 = v6;
 assign o_u6 = u6;
 assign o_v7 = v7;
endmodule
module subc_520000207 #(parameter W=8, K=0)(input clk, input [W-1:0] d, input e, output [W-1:0] q); generate if (K==0) assign q = e ? d : ~d; else if (K==1) begin reg [W-1:0] r; always @(posedge clk) if (e) r <= d; assign q = r; end else begin reg [W-1:0] r [0:K-1]; integer i; always @(posedge clk) begin r[0] <= d; for (i=1;i<K;i=i+1) r[i] <= r[i-1] + e; end assign q = r[K-1]; end endgenerate endmodule
