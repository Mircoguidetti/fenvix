//C clk=2,clk2=6@1
module c_520000054(input clk, clk2, rn, s, t, input [2:0] n, input [7:0] a, b, output [7:0] o_v1, output [7:0] o_u1, output [7:0] o_v2, output [7:0] o_v3, output [7:0] o_v4, output [7:0] o_v5, output [7:0] o_v6, output [7:0] o_v7);
 function [7:0] f(input [7:0] p, q); integer j; begin f = 0; for (j=0;j<8;j=j+1) f[j] = p[j] ^ q[7-j]; f = f ^ (p >> 1); end endfunction
 reg [7:0] tk; task tt(input [7:0] p, output [7:0] o); begin o = p ^ 5; if (p[1]) o = o + 1; end endtask
 wire [7:0] v1 = (11 - (((a[0] ? a : a) < b) ? {a[0],b[7:1]} : {a[0],b[7:1]})); wire [7:0] u1 = (11 - (((a[0] ? a : a) < b) ? {a[0],b[7:1]} : {a[0],b[7:1]}));
 reg [7:0] v2; always @(posedge clk or negedge rn) if (!rn) v2 <= 4; else begin v2 <= ((a + v1) & f(u1, b)); if (s) v2[n] <= a[0]; end
 reg [7:0] v3; always @(posedge clk2 or negedge rn) if (!rn) v3 <= 0; else begin v3 <= (a | (a + u1)); if (((((v2 ^ u1) == u1) ? b : v1) != {a[0],b[7:1]})) v3[n] <= ((b / b) == {a[0],b[7:1]}); end
 reg [7:0] v4; always_latch if (s) v4 = f((b + v1), (~7));
 wire [7:0] v5; assign v5[3:0] = ((v1 % b) % a); assign v5[7:4] = (b | (u1 - v1));
 wire [7:0] v6; assign v6[3:0] = 5; assign v6[7:4] = f((v1 & u1), ({a[0],b[7:1]} ^ {a[0],b[7:1]}));
 reg [7:0] v7; always @(negedge clk or negedge rn) if (!rn) v7 <= 7; else begin v7 <= (f(v4, v4) + (b >> n)); if (t) v7[n] <= ((v5 - b) != 12); end
 assign o_v1 = v1;
 assign o_u1 = u1;
 assign o_v2 = v2;
 assign o_v3 = v3;
 assign o_v4 = v4;
 assign o_v5 = v5;
 assign o_v6 = v6;
 assign o_v7 = v7;
endmodule
module subc_520000054 #(parameter W=8, K=0)(input clk, input [W-1:0] d, input e, output [W-1:0] q); generate if (K==0) assign q = e ? d : ~d; else if (K==1) begin reg [W-1:0] r; always @(posedge clk) if (e) r <= d; assign q = r; end else begin reg [W-1:0] r [0:K-1]; integer i; always @(posedge clk) begin r[0] <= d; for (i=1;i<K;i=i+1) r[i] <= r[i-1] + e; end assign q = r[K-1]; end endgenerate endmodule
