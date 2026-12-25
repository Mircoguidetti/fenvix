//C clk=2,clk2=6@1
module c_520000139(input clk, clk2, rn, s, t, input [2:0] n, input [7:0] a, b, output [7:0] o_v1, output [7:0] o_u1, output [7:0] o_v2, output [7:0] o_v3, output [7:0] o_v4, output [7:0] o_u4, output [7:0] o_v5, output [7:0] o_v6, output [7:0] o_u6, output [7:0] o_v7, output [7:0] o_v8, output [7:0] o_u8, output [7:0] o_v9);
 function [7:0] f(input [7:0] p, q); integer j; begin f = 0; for (j=0;j<8;j=j+1) f[j] = p[j] | q[7-j]; f = f ^ (p >> 1); end endfunction
 reg [7:0] tk; task tt(input [7:0] p, output [7:0] o); begin o = p ^ 1; if (p[1]) o = o + 1; end endtask
 wire [7:0] v1 = (f({a[0],b[7:1]}, a) << 2); wire [7:0] u1 = (f({a[0],b[7:1]}, a) << 2);
 wire [7:0] v2; assign v2[3:0] = f(b, f(u1, {a[0],b[7:1]})); assign v2[7:4] = {b[3:0], b[7:4]};
 wire [7:0] v3; assign v3[3:0] = b; assign v3[7:4] = f(f(v1, u1), f(6, 14));
 wire [7:0] v4 = (v1 & (v1 / b)); wire [7:0] u4 = (v1 & (v1 / b));
 reg [7:0] v5; always @(negedge clk or negedge rn) if (!rn) v5 <= 1; else begin v5 <= (v2 >> 1); if (((1 + a) < v1)) v5[n] <= v1[4]; end
 reg [7:0] v6, u6; always @(posedge clk2) v6 <= (~(v4[7] ? u4 : v5)); always @(posedge clk2) u6 <= (~(v4[7] ? u4 : v5));
 reg [7:0] v7, u7; always @(posedge clk2) begin u7 = (v4 & (17 - 15)); if (((u4 - v6) == v2)) u7 = u7 + f(v3, v5); v7 <= u7 ^ v7; end
 reg [7:0] v8, u8; always @(posedge clk) v8 <= v3; always @(posedge clk) u8 <= v3;
 reg [7:0] v9; always_latch if (v1[4]) v9 = {b[3:0], a[7:4]};
 assign o_v1 = v1;
 assign o_u1 = u1;
 assign o_v2 = v2;
 assign o_v3 = v3;
 assign o_v4 = v4;
 assign o_u4 = u4;
 assign o_v5 = v5;
 assign o_v6 = v6;
 assign o_u6 = u6;
 assign o_v7 = v7;
 assign o_v8 = v8;
 assign o_u8 = u8;
 assign o_v9 = v9;
endmodule
module subc_520000139 #(parameter W=8, K=0)(input clk, input [W-1:0] d, input e, output [W-1:0] q); generate if (K==0) assign q = e ? d : ~d; else if (K==1) begin reg [W-1:0] r; always @(posedge clk) if (e) r <= d; assign q = r; end else begin reg [W-1:0] r [0:K-1]; integer i; always @(posedge clk) begin r[0] <= d; for (i=1;i<K;i=i+1) r[i] <= r[i-1] + e; end assign q = r[K-1]; end endgenerate endmodule
