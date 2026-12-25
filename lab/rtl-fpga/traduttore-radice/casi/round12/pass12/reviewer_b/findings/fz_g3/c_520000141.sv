//C clk=2,clk2=6@1
module c_520000141(input clk, clk2, rn, s, t, input [3:0] n, input [15:0] a, b, output [15:0] o_v1, output [15:0] o_v2, output [15:0] o_v3, output [15:0] o_v4, output [15:0] o_u4, output [15:0] o_v5, output [15:0] o_v6, output [15:0] o_v7, output [15:0] o_u7, output [15:0] o_v8, output [15:0] o_u8);
 function [15:0] f(input [15:0] p, q); integer j; begin f = 0; for (j=0;j<16;j=j+1) f[j] = p[j] ^ q[15-j]; if (p[0]) f = f + q; end endfunction
 reg [15:0] tk; task tt(input [15:0] p, output [15:0] o); begin o = p ^ 1; if (p[1]) o = o + 1; end endtask
 reg [15:0] v1, u1; always @(posedge clk2) begin u1 = ((~a) + f(5, {a[0],b[15:1]})); if (t) u1 = u1 + ((b == 15) ? {a[0],b[15:1]} : {a[0],b[15:1]}); v1 <= u1 ^ v1; end
 reg [15:0] v2; always @* begin tt((b - b), v2); if (a[0]) tt(v2, v2); end
 reg [15:0] v3; always @* begin tt((~a), v3); if (b[1]) tt(v3, v3); end
 wire [15:0] v4 = v1; wire [15:0] u4 = v1;
 wire [15:0] v5; genvar g5; generate for (g5=0; g5<16; g5=g5+1) begin : G5 reg q; always @(posedge clk) q <= a[g5] ^ s; assign v5[g5] = q; end endgenerate
 wire [15:0] v6; assign v6[7:0] = (v5 << 2); assign v6[15:8] = (~(b | v1));
 reg [15:0] v7, u7; always @(negedge clk) begin u7 = 0; if (v3[6]) u7 = u7 + (v3[6] ? u4 : v3); v7 <= u7 + v7; end
 reg [15:0] v8, u8; always @(posedge clk2) v8 <= ((v6[11] ? b : {a[0],b[15:1]}) + f(v3, v4)); always @(posedge clk2) u8 <= ((v6[11] ? b : {a[0],b[15:1]}) + f(v3, v4));
 assign o_v1 = v1;
 assign o_v2 = v2;
 assign o_v3 = v3;
 assign o_v4 = v4;
 assign o_u4 = u4;
 assign o_v5 = v5;
 assign o_v6 = v6;
 assign o_v7 = v7;
 assign o_u7 = u7;
 assign o_v8 = v8;
 assign o_u8 = u8;
endmodule
module subc_520000141 #(parameter W=8, K=0)(input clk, input [W-1:0] d, input e, output [W-1:0] q); generate if (K==0) assign q = e ? d : ~d; else if (K==1) begin reg [W-1:0] r; always @(posedge clk) if (e) r <= d; assign q = r; end else begin reg [W-1:0] r [0:K-1]; integer i; always @(posedge clk) begin r[0] <= d; for (i=1;i<K;i=i+1) r[i] <= r[i-1] + e; end assign q = r[K-1]; end endgenerate endmodule
