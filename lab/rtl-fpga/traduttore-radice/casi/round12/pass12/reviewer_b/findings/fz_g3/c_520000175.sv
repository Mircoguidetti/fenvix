//C clk=2,clk2=6@1
module c_520000175(input clk, clk2, rn, s, t, input [2:0] n, input [7:0] a, b, output [7:0] o_v1, output [7:0] o_v2, output [7:0] o_v3, output [7:0] o_v4, output [7:0] o_v5, output [7:0] o_v6, output [7:0] o_v7, output [7:0] o_u7, output [7:0] o_v8);
 function [7:0] f(input [7:0] p, q); integer j; begin f = 0; for (j=0;j<8;j=j+1) f[j] = p[j] | q[7-j];  end endfunction
 reg [7:0] tk; task tt(input [7:0] p, output [7:0] o); begin o = p ^ 8; if (p[1]) o = o + 1; end endtask
 reg [7:0] v1, u1; always @(posedge clk2) begin u1 = ((b << 1) + f({a[0],b[7:1]}, 11)); if (a[0]) u1 = u1 + (a % 3); v1 <= u1 + v1; end
 reg [7:0] v2; always @(posedge clk or negedge rn) if (!rn) v2 <= 3; else begin v2 <= f(((v1 > b) ? v1 : b), f(v1, v1)); if (((b | {a[0],b[7:1]}) > b)) v2[n] <= (f(a, v1) > {a[0],b[7:1]}); end
 reg [7:0] v3; always_latch if (b[1]) v3 = ((b | {a[0],b[7:1]}) ^ a);
 wire [7:0] v4; assign v4[3:0] = (v3 & (v3 + v1)); assign v4[7:4] = (~((({a[0],b[7:1]} >> 2) < 0) ? v1 : a));
 wire [7:0] v5; assign v5[3:0] = ((f(v3, v2) == v4) ? (a | v3) : f({a[0],b[7:1]}, v4)); assign v5[7:4] = a;
 reg [7:0] v6; always_latch if (t) v6 = v2;
 reg [7:0] v7, u7; always @(posedge clk) v7 <= (t ? v4 : (s ? v3 : v6)); always @(posedge clk) u7 <= (t ? v4 : (s ? v3 : v6));
 wire [7:0] v8; assign v8[3:0] = ((u7 - u7) << n); assign v8[7:4] = ((v2 - u7) | (~10));
 assign o_v1 = v1;
 assign o_v2 = v2;
 assign o_v3 = v3;
 assign o_v4 = v4;
 assign o_v5 = v5;
 assign o_v6 = v6;
 assign o_v7 = v7;
 assign o_u7 = u7;
 assign o_v8 = v8;
endmodule
module subc_520000175 #(parameter W=8, K=0)(input clk, input [W-1:0] d, input e, output [W-1:0] q); generate if (K==0) assign q = e ? d : ~d; else if (K==1) begin reg [W-1:0] r; always @(posedge clk) if (e) r <= d; assign q = r; end else begin reg [W-1:0] r [0:K-1]; integer i; always @(posedge clk) begin r[0] <= d; for (i=1;i<K;i=i+1) r[i] <= r[i-1] + e; end assign q = r[K-1]; end endgenerate endmodule
