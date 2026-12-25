//C clk=2,clk2=6@1
module c_520000011(input clk, clk2, rn, s, t, input [2:0] n, input [7:0] a, b, output [7:0] o_v1, output [7:0] o_u1, output [7:0] o_v2, output [7:0] o_v3, output [7:0] o_v4, output [7:0] o_v5, output [7:0] o_u5, output [7:0] o_v6);
 function [7:0] f(input [7:0] p, q); integer j; begin f = 0; for (j=0;j<8;j=j+1) f[j] = p[j] | q[7-j]; f = f ^ (p >> 1); end endfunction
 reg [7:0] tk; task tt(input [7:0] p, output [7:0] o); begin o = p ^ 0; if (p[1]) o = o + 1; end endtask
 wire [7:0] v1 = f((b + {a[0],b[7:1]}), (a % a)); wire [7:0] u1 = f((b + {a[0],b[7:1]}), (a % a));
 reg [7:0] v2, u2; always @(negedge clk) begin u2 = ((~v1) << 1);  v2 <= u2 + v2; end
 reg [7:0] v3; always @(posedge clk or negedge rn) if (!rn) v3 <= 2; else begin v3 <= ((u1 + v1) ^ f(18, v2)); if (v1[1]) v3[n] <= s; end
 reg [7:0] v4; always @* begin v4 = (f(v1, v3) >> 1); if (((u1 - u1) > u1)) v4[3:0] = v2; v4[n] = ((a[0] ? 7 : 1) > v1); end
 wire [7:0] v5 = (s ? (a - v4) : ((v4 != 16) ? u1 : v2)); wire [7:0] u5 = (s ? (a - v4) : ((v4 != 16) ? u1 : v2));
 reg [7:0] v6; always @(posedge clk or negedge rn) if (!rn) v6 <= 2; else begin v6 <= ({a[3:0], b[7:4]} & (v5[0] ? v2 : v5)); if (v3[7]) v6[n] <= s; end
 assign o_v1 = v1;
 assign o_u1 = u1;
 assign o_v2 = v2;
 assign o_v3 = v3;
 assign o_v4 = v4;
 assign o_v5 = v5;
 assign o_u5 = u5;
 assign o_v6 = v6;
endmodule
module subc_520000011 #(parameter W=8, K=0)(input clk, input [W-1:0] d, input e, output [W-1:0] q); generate if (K==0) assign q = e ? d : ~d; else if (K==1) begin reg [W-1:0] r; always @(posedge clk) if (e) r <= d; assign q = r; end else begin reg [W-1:0] r [0:K-1]; integer i; always @(posedge clk) begin r[0] <= d; for (i=1;i<K;i=i+1) r[i] <= r[i-1] + e; end assign q = r[K-1]; end endgenerate endmodule
