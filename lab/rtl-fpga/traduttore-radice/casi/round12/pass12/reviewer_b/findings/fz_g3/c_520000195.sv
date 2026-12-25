//C clk=2,clk2=6@1
module c_520000195(input clk, clk2, rn, s, t, input [2:0] n, input [7:0] a, b, output [7:0] o_v1, output [7:0] o_v2, output [7:0] o_u2, output [7:0] o_v3, output [7:0] o_v4, output [7:0] o_v5, output [7:0] o_v6);
 function [7:0] f(input [7:0] p, q); integer j; begin f = 0; for (j=0;j<8;j=j+1) f[j] = p[j] | q[7-j];  end endfunction
 reg [7:0] tk; task tt(input [7:0] p, output [7:0] o); begin o = p ^ 2; if (p[1]) o = o + 1; end endtask
 reg [7:0] m1 [0:3]; always @(posedge clk) if (((b / a) < a)) m1[n[1:0]] <= (f(b, {a[0],b[7:1]}) - (~{a[0],b[7:1]})); wire [7:0] v1 = m1[b[1:0]];
 reg [7:0] v2, u2; always @(posedge clk) v2 <= ({b[3:0], a[7:4]} ^ v1); always @(posedge clk) u2 <= ({b[3:0], a[7:4]} ^ v1);
 wire [7:0] v3; assign v3[3:0] = f((a ^ {a[0],b[7:1]}), u2); assign v3[7:4] = (s ? b : {a[0],b[7:1]});
 reg [7:0] v4; always @* begin v4 = v2; if (({b[3:0], b[7:4]} == b)) v4[3:0] = (~v1); v4[n] = (f(v1, v3) < 12); end
 wire [7:0] v5; genvar g5; generate for (g5=0; g5<8; g5=g5+1) begin : G5 assign v5[g5] = v4[g5] ^ a[7-g5]; end endgenerate
 wire [7:0] v6; assign v6[3:0] = (v2 / 3); assign v6[7:4] = v5;
 assign o_v1 = v1;
 assign o_v2 = v2;
 assign o_u2 = u2;
 assign o_v3 = v3;
 assign o_v4 = v4;
 assign o_v5 = v5;
 assign o_v6 = v6;
endmodule
module subc_520000195 #(parameter W=8, K=0)(input clk, input [W-1:0] d, input e, output [W-1:0] q); generate if (K==0) assign q = e ? d : ~d; else if (K==1) begin reg [W-1:0] r; always @(posedge clk) if (e) r <= d; assign q = r; end else begin reg [W-1:0] r [0:K-1]; integer i; always @(posedge clk) begin r[0] <= d; for (i=1;i<K;i=i+1) r[i] <= r[i-1] + e; end assign q = r[K-1]; end endgenerate endmodule
