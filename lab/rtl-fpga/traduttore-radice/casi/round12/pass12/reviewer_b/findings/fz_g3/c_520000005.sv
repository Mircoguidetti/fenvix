//C clk=2,clk2=6@1
module c_520000005(input clk, clk2, rn, s, t, input [2:0] n, input [7:0] a, b, output [7:0] o_v1, output [7:0] o_v2, output [7:0] o_v3, output [7:0] o_v4, output [7:0] o_v5, output [7:0] o_v6, output [7:0] o_v7, output [7:0] o_v8, output [7:0] o_v9);
 function [7:0] f(input [7:0] p, q); integer j; begin f = 0; for (j=0;j<8;j=j+1) f[j] = p[j] ^ q[7-j];  end endfunction
 reg [7:0] tk; task tt(input [7:0] p, output [7:0] o); begin o = p ^ 6; if (p[1]) o = o + 1; end endtask
 wire [7:0] v1; assign v1[3:0] = ((a + 16) % a); assign v1[7:4] = a;
 reg [7:0] v2; always @* if (((b / 3) > b)) v2 = ((~v1) ^ (((v1 | v1) < 15) ? v1 : a)); else if ((f(v1, v1) != b)) v2 = (a << n);
 wire [7:0] v3; genvar g3; generate for (g3=0; g3<8; g3=g3+1) begin : G3 reg q; always @(posedge clk) q <= b[g3] ^ s; assign v3[g3] = q; end endgenerate
 wire [7:0] v4; assign v4[3:0] = 0; assign v4[7:4] = {a[3:0], b[7:4]};
 reg [7:0] v5, u5; always @(negedge clk) begin u5 = ((((v3 - v4) == b) ? 19 : v4) & (a << 2)); if ((({a[0],b[7:1]} & v4) > v3)) u5 = u5 + f(v3, 16); v5 <= u5 + v5; end
 reg [7:0] v6; always_latch if (a[0]) v6 = b;
 wire [7:0] v7; genvar g7; generate for (g7=0; g7<8; g7=g7+1) begin : G7 reg q; always @(posedge clk) q <= a[g7] ^ s; assign v7[g7] = q; end endgenerate
 reg [7:0] v8; always @* begin tt((v3 | v3), v8); if (((17 + v1) < v5)) tt(v8, v8); end
 reg [7:0] m9 [0:3]; always @(posedge clk2) if (v3[5]) m9[n[1:0]] <= v3; wire [7:0] v9 = m9[a[1:0]];
 assign o_v1 = v1;
 assign o_v2 = v2;
 assign o_v3 = v3;
 assign o_v4 = v4;
 assign o_v5 = v5;
 assign o_v6 = v6;
 assign o_v7 = v7;
 assign o_v8 = v8;
 assign o_v9 = v9;
endmodule
module subc_520000005 #(parameter W=8, K=0)(input clk, input [W-1:0] d, input e, output [W-1:0] q); generate if (K==0) assign q = e ? d : ~d; else if (K==1) begin reg [W-1:0] r; always @(posedge clk) if (e) r <= d; assign q = r; end else begin reg [W-1:0] r [0:K-1]; integer i; always @(posedge clk) begin r[0] <= d; for (i=1;i<K;i=i+1) r[i] <= r[i-1] + e; end assign q = r[K-1]; end endgenerate endmodule
