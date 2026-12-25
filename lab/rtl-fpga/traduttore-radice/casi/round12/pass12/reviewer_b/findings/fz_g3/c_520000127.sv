//C clk=2,clk2=6@1
module c_520000127(input clk, clk2, rn, s, t, input [1:0] n, input [3:0] a, b, output [3:0] o_v1, output [3:0] o_v2, output [3:0] o_u2, output [3:0] o_v3, output [3:0] o_v4, output [3:0] o_u4, output [3:0] o_v5, output [3:0] o_v6, output [3:0] o_u6, output [3:0] o_v7);
 function [3:0] f(input [3:0] p, q); integer j; begin f = 0; for (j=0;j<4;j=j+1) f[j] = p[j] & q[3-j];  end endfunction
 reg [3:0] tk; task tt(input [3:0] p, output [3:0] o); begin o = p ^ 5; if (p[1]) o = o + 1; end endtask
 reg [3:0] v1; always @* if (({a[0],b[3:1]} > a)) v1 = (({a[0],b[3:1]} + 15) + b); else if (((s ? b : b) == a)) v1 = {b[1:0], a[3:2]};
 wire [3:0] v2 = {b[1:0], a[3:2]}; wire [3:0] u2 = {b[1:0], a[3:2]};
 reg [3:0] v3; always @(posedge clk or negedge rn) if (!rn) v3 <= 1; else begin v3 <= v2; if ((f(v1, v1) < 14)) v3[n] <= t; end
 wire [3:0] v4 = {b[1:0], b[3:2]}; wire [3:0] u4 = {b[1:0], b[3:2]};
 wire [3:0] v5; assign v5[1:0] = b; assign v5[3:2] = ((b[1] ? v3 : v2) & {b[1:0], b[3:2]});
 reg [3:0] v6, u6; always @(posedge clk2) v6 <= (v1[2] ? v2 : {a[1:0], a[3:2]}); always @(posedge clk2) u6 <= (v1[2] ? v2 : {a[1:0], a[3:2]});
 reg [3:0] v7; always_latch if (v5[0]) v7 = f((u6 & v3), {a[1:0], b[3:2]});
 assign o_v1 = v1;
 assign o_v2 = v2;
 assign o_u2 = u2;
 assign o_v3 = v3;
 assign o_v4 = v4;
 assign o_u4 = u4;
 assign o_v5 = v5;
 assign o_v6 = v6;
 assign o_u6 = u6;
 assign o_v7 = v7;
endmodule
module subc_520000127 #(parameter W=8, K=0)(input clk, input [W-1:0] d, input e, output [W-1:0] q); generate if (K==0) assign q = e ? d : ~d; else if (K==1) begin reg [W-1:0] r; always @(posedge clk) if (e) r <= d; assign q = r; end else begin reg [W-1:0] r [0:K-1]; integer i; always @(posedge clk) begin r[0] <= d; for (i=1;i<K;i=i+1) r[i] <= r[i-1] + e; end assign q = r[K-1]; end endgenerate endmodule
