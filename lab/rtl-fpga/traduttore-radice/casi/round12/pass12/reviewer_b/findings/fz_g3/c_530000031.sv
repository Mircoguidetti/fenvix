//C clk=2,clk2=6@1
module c_530000031(input clk, clk2, rn, s, t, input [2:0] n, input [7:0] a, b, output [7:0] o_v1, output [7:0] o_v2, output [7:0] o_v3, output [7:0] o_v4, output [7:0] o_v5, output [7:0] o_v6, output [7:0] o_v7);
 function [7:0] f(input [7:0] p, q); integer j; begin f = 0; for (j=0;j<8;j=j+1) f[j] = p[j] & q[7-j]; if (p[0]) f = f + q; end endfunction
 reg [7:0] tk; task tt(input [7:0] p, output [7:0] o); begin o = p ^ 8; if (p[1]) o = o + 1; end endtask
 wire [7:0] v1; genvar g1; generate for (g1=0; g1<8; g1=g1+1) begin : G1 if (g1==0) assign v1[0] = b[1]; else assign v1[g1] = v1[g1-1] & a[g1] | b[g1]; end endgenerate
 reg [7:0] v2; always @* if ((((({a[0],b[7:1]} - 10) == 0) ? a : 16) > a)) v2 = {a[0],b[7:1]}; else if (((11 + {a[0],b[7:1]}) != v1)) v2 = (v1 / b);
 reg [7:0] v3; always_latch if (b[1]) v3 = (17 & (v1 << n));
 reg [7:0] m4 [0:3]; always @(posedge clk2) if (({b[3:0], b[7:4]} != v1)) m4[n[1:0]] <= a; wire [7:0] v4 = m4[a[1:0]];
 wire [7:0] v5; assign v5[3:0] = ((v2 >> n[1:0]) - (b[1] ? v4 : v4)); assign v5[7:4] = v1;
 reg [7:0] v6; always_latch if (v3[0]) v6 = (v5 - (v5 & v3));
 wire [7:0] v7; genvar g7; generate for (g7=0; g7<8; g7=g7+1) begin : G7 if (g7==0) assign v7[0] = t; else assign v7[g7] = v7[g7-1] & a[g7] | b[g7]; end endgenerate
 assign o_v1 = v1;
 assign o_v2 = v2;
 assign o_v3 = v3;
 assign o_v4 = v4;
 assign o_v5 = v5;
 assign o_v6 = v6;
 assign o_v7 = v7;
endmodule
module subc_530000031 #(parameter W=8, K=0)(input clk, input [W-1:0] d, input e, output [W-1:0] q); generate if (K==0) assign q = e ? d : ~d; else if (K==1) begin reg [W-1:0] r; always @(posedge clk) if (e) r <= d; assign q = r; end else begin reg [W-1:0] r [0:K-1]; integer i; always @(posedge clk) begin r[0] <= d; for (i=1;i<K;i=i+1) r[i] <= r[i-1] + e; end assign q = r[K-1]; end endgenerate endmodule
