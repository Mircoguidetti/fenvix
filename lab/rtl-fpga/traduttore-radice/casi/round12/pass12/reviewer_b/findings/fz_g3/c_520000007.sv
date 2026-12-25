//C clk=2,clk2=6@1
module c_520000007(input clk, clk2, rn, s, t, input [4:0] n, input [39:0] a, b, output [39:0] o_v1, output [39:0] o_u1, output [39:0] o_v2, output [39:0] o_v3, output [39:0] o_v4, output [39:0] o_v5, output [39:0] o_u5, output [39:0] o_v6, output [39:0] o_u6, output [39:0] o_v7);
 function [39:0] f(input [39:0] p, q); integer j; begin f = 0; for (j=0;j<40;j=j+1) f[j] = p[j] ^ q[39-j]; if (p[0]) f = f + q; end endfunction
 reg [39:0] tk; task tt(input [39:0] p, output [39:0] o); begin o = p ^ 5; if (p[1]) o = o + 1; end endtask
 reg [39:0] v1, u1; always @(posedge clk2) begin u1 = (~5);  v1 <= u1 & v1; end
 reg [39:0] v2; always @* if ((f(u1, v1) == {a[0],b[39:1]})) v2 = (a + (u1 | a)); else if (((t ? u1 : u1) != b)) v2 = (16 + u1);
 reg [39:0] v3; always @* begin tt((~12), v3); if ((v2 < v1)) tt(v3, v3); end
 wire [39:0] v4; assign v4[19:0] = (((v2 < v3) ? u1 : v2) >> n[1:0]); assign v4[39:20] = ((v1 + v3) - ({a[0],b[39:1]} | u1));
 reg [39:0] v5, u5; always @(posedge clk) v5 <= ((v3 / a) & f(v2, v1)); always @(posedge clk) u5 <= ((v3 / a) & f(v2, v1));
 wire [39:0] v6 = ((v4[12] ? v3 : 5) ^ (7 / b)); wire [39:0] u6 = ((v4[12] ? v3 : 5) ^ (7 / b));
 wire [39:0] v7; genvar g7; generate for (g7=0; g7<40; g7=g7+1) begin : G7 reg q; always @(posedge clk) q <= b[g7] ^ s; assign v7[g7] = q; end endgenerate
 assign o_v1 = v1;
 assign o_u1 = u1;
 assign o_v2 = v2;
 assign o_v3 = v3;
 assign o_v4 = v4;
 assign o_v5 = v5;
 assign o_u5 = u5;
 assign o_v6 = v6;
 assign o_u6 = u6;
 assign o_v7 = v7;
endmodule
module subc_520000007 #(parameter W=8, K=0)(input clk, input [W-1:0] d, input e, output [W-1:0] q); generate if (K==0) assign q = e ? d : ~d; else if (K==1) begin reg [W-1:0] r; always @(posedge clk) if (e) r <= d; assign q = r; end else begin reg [W-1:0] r [0:K-1]; integer i; always @(posedge clk) begin r[0] <= d; for (i=1;i<K;i=i+1) r[i] <= r[i-1] + e; end assign q = r[K-1]; end endgenerate endmodule
