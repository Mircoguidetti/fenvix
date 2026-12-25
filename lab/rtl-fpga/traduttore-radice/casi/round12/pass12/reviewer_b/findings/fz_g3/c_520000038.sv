//C clk=2,clk2=6@1
module c_520000038(input clk, clk2, rn, s, t, input [2:0] n, input [7:0] a, b, output [7:0] o_v1, output [7:0] o_v2, output [7:0] o_u2, output [7:0] o_v3, output [7:0] o_v4, output [7:0] o_v5, output [7:0] o_v6, output [7:0] o_u6, output [7:0] o_v7, output [7:0] o_v8, output [7:0] o_u8);
 function [7:0] f(input [7:0] p, q); integer j; begin f = 0; for (j=0;j<8;j=j+1) f[j] = p[j] | q[7-j]; f = f ^ (p >> 1); end endfunction
 reg [7:0] tk; task tt(input [7:0] p, output [7:0] o); begin o = p ^ 1; if (p[1]) o = o + 1; end endtask
 reg [7:0] v1; always @* begin v1 = ((b + b) & 16); if (b[1]) v1[3:0] = ({a[0],b[7:1]} / 3); v1[n] = ((5 ^ a) == b); end
 wire [7:0] v2 = ((b | 17) - (a + v1)); wire [7:0] u2 = ((b | 17) - (a + v1));
 reg [7:0] v3; always @(posedge clk2 or negedge rn) if (!rn) v3 <= 7; else begin v3 <= (f(u2, b) & (b + v2)); if (((b[1] ? u2 : v2) < b)) v3[n] <= (f(6, v1) != v1); end
 reg [7:0] v4; always @* begin tt((v2 - b), v4); if (((v3 % b) != v1)) tt(v4, v4); end
 reg [7:0] v5, u5; always @(posedge clk) begin u5 = {b[3:0], b[7:4]};  v5 <= u5 + v5; end
 wire [7:0] v6 = v3; wire [7:0] u6 = v3;
 wire [7:0] v7; genvar g7; generate for (g7=0; g7<8; g7=g7+1) begin : G7 if (g7==0) assign v7[0] = t; else assign v7[g7] = v7[g7-1] & a[g7] | b[g7]; end endgenerate
 reg [7:0] v8, u8; always @(negedge clk) v8 <= ((u6 & u2) ^ f(v6, v6)); always @(negedge clk) u8 <= ((u6 & u2) ^ f(v6, v6));
 assign o_v1 = v1;
 assign o_v2 = v2;
 assign o_u2 = u2;
 assign o_v3 = v3;
 assign o_v4 = v4;
 assign o_v5 = v5;
 assign o_v6 = v6;
 assign o_u6 = u6;
 assign o_v7 = v7;
 assign o_v8 = v8;
 assign o_u8 = u8;
endmodule
module subc_520000038 #(parameter W=8, K=0)(input clk, input [W-1:0] d, input e, output [W-1:0] q); generate if (K==0) assign q = e ? d : ~d; else if (K==1) begin reg [W-1:0] r; always @(posedge clk) if (e) r <= d; assign q = r; end else begin reg [W-1:0] r [0:K-1]; integer i; always @(posedge clk) begin r[0] <= d; for (i=1;i<K;i=i+1) r[i] <= r[i-1] + e; end assign q = r[K-1]; end endgenerate endmodule
