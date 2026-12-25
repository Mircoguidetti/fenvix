//C clk=2,clk2=6@1
module c_530000111(input clk, clk2, rn, s, t, input [2:0] n, input [7:0] a, b, output [7:0] o_v1, output [7:0] o_v2, output [7:0] o_v3, output [7:0] o_v4, output [7:0] o_v5, output [7:0] o_v6, output [7:0] o_v7, output [7:0] o_u7, output [7:0] o_v8);
 function [7:0] f(input [7:0] p, q); integer j; begin f = 0; for (j=0;j<8;j=j+1) f[j] = p[j] | q[7-j];  end endfunction
 reg [7:0] tk; task tt(input [7:0] p, output [7:0] o); begin o = p ^ 2; if (p[1]) o = o + 1; end endtask
 reg [7:0] v1; always @(posedge clk or negedge rn) if (!rn) v1 <= 1; else begin v1 <= ((a >> n[1:0]) ^ f(b, a)); if ((3 == {a[0],b[7:1]})) v1[n] <= ((a | b) == a); end
 reg [7:0] v2; always @(negedge clk or negedge rn) if (!rn) v2 <= 1; else begin v2 <= ((a / a) - 5); if (v1[1]) v2[n] <= t; end
 wire [7:0] v3; assign v3[3:0] = 0; assign v3[7:4] = a;
 reg [7:0] m4 [0:3]; always @(posedge clk) if (t) m4[n[1:0]] <= v1; wire [7:0] v4 = m4[a[1:0]];
 reg [7:0] v5; always @* begin v5 = (v2 - 19); if (v1[1]) v5[3:0] = (v3 ^ b); v5[n] = (2 == v4); end
 reg [7:0] v6; always_latch if (b[1]) v6 = v3;
 wire [7:0] v7 = ((v4 | v5) - v3); wire [7:0] u7 = ((v4 | v5) - v3);
 wire [7:0] v8; genvar g8; generate for (g8=0; g8<8; g8=g8+1) begin : G8 reg q; always @(posedge clk) q <= a[g8] ^ s; assign v8[g8] = q; end endgenerate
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
module subc_530000111 #(parameter W=8, K=0)(input clk, input [W-1:0] d, input e, output [W-1:0] q); generate if (K==0) assign q = e ? d : ~d; else if (K==1) begin reg [W-1:0] r; always @(posedge clk) if (e) r <= d; assign q = r; end else begin reg [W-1:0] r [0:K-1]; integer i; always @(posedge clk) begin r[0] <= d; for (i=1;i<K;i=i+1) r[i] <= r[i-1] + e; end assign q = r[K-1]; end endgenerate endmodule
