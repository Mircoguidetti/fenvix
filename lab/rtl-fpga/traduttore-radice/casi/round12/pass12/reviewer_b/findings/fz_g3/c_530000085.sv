//C clk=2,clk2=6@1
module c_530000085(input clk, clk2, rn, s, t, input [2:0] n, input [7:0] a, b, output [7:0] o_v1, output [7:0] o_u1, output [7:0] o_v2, output [7:0] o_v3, output [7:0] o_v4, output [7:0] o_v5, output [7:0] o_v6, output [7:0] o_v7, output [7:0] o_v8, output [7:0] o_u8, output [7:0] o_v9);
 function [7:0] f(input [7:0] p, q); integer j; begin f = 0; for (j=0;j<8;j=j+1) f[j] = p[j] & q[7-j]; if (p[0]) f = f + q; end endfunction
 reg [7:0] tk; task tt(input [7:0] p, output [7:0] o); begin o = p ^ 4; if (p[1]) o = o + 1; end endtask
 reg [7:0] v1, u1; always @(posedge clk) begin u1 = (a + ({a[0],b[7:1]} ^ b)); if (s) u1 = u1 + (b | 8); v1 <= u1 + v1; end
 reg [7:0] v2; always @* begin tt(({a[0],b[7:1]} | a), v2); if (b[1]) tt(v2, v2); end
 wire [7:0] v3; assign v3[3:0] = f({a[0],b[7:1]}, {b[3:0], b[7:4]}); assign v3[7:4] = ((v1 + v2) + {a[3:0], b[7:4]});
 reg [7:0] m4 [0:3]; always @(posedge clk) if (t) m4[n[1:0]] <= ((u1 | v1) & (1 & v3)); wire [7:0] v4 = m4[a[1:0]];
 reg [7:0] v5; always @* begin v5 = ((s ? {a[0],b[7:1]} : v4) >> 1); if ((((v4 == u1) ? b : a) == u1)) v5[3:0] = 6; v5[n] = s; end
 wire [7:0] v6; subc_530000085 #(.W(8),.K(0)) i6(.clk(clk2), .d((~7)), .e(a[0]), .q(v6));
 reg [7:0] v7; always @* begin v7 = b; if (b[1]) v7[3:0] = (2 >> 2); v7[n] = ({b[3:0], a[7:4]} != v4); end
 wire [7:0] v8 = ((~v6) | (14 % a)); wire [7:0] u8 = ((~v6) | (14 % a));
 reg [7:0] v9; always_latch if (v3[4]) v9 = ((19 ^ u8) + (v1 + v3));
 assign o_v1 = v1;
 assign o_u1 = u1;
 assign o_v2 = v2;
 assign o_v3 = v3;
 assign o_v4 = v4;
 assign o_v5 = v5;
 assign o_v6 = v6;
 assign o_v7 = v7;
 assign o_v8 = v8;
 assign o_u8 = u8;
 assign o_v9 = v9;
endmodule
module subc_530000085 #(parameter W=8, K=0)(input clk, input [W-1:0] d, input e, output [W-1:0] q); generate if (K==0) assign q = e ? d : ~d; else if (K==1) begin reg [W-1:0] r; always @(posedge clk) if (e) r <= d; assign q = r; end else begin reg [W-1:0] r [0:K-1]; integer i; always @(posedge clk) begin r[0] <= d; for (i=1;i<K;i=i+1) r[i] <= r[i-1] + e; end assign q = r[K-1]; end endgenerate endmodule
