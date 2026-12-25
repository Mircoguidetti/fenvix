//C clk=2,clk2=6@1
module c_520000103(input clk, clk2, rn, s, t, input [2:0] n, input [7:0] a, b, output [7:0] o_v1, output [7:0] o_v2, output [7:0] o_v3, output [7:0] o_v4, output [7:0] o_u4, output [7:0] o_v5);
 function [7:0] f(input [7:0] p, q); integer j; begin f = 0; for (j=0;j<8;j=j+1) f[j] = p[j] ^ q[7-j]; f = f ^ (p >> 1); end endfunction
 reg [7:0] tk; task tt(input [7:0] p, output [7:0] o); begin o = p ^ 0; if (p[1]) o = o + 1; end endtask
 wire [7:0] v1; assign v1[3:0] = ((b / b) + (11 | {a[0],b[7:1]})); assign v1[7:4] = (2 | f({a[0],b[7:1]}, b));
 wire [7:0] v2; assign v2[3:0] = ((v1 + v1) >> n[1:0]); assign v2[7:4] = (({a[0],b[7:1]} & 8) | (~b));
 reg [7:0] v3; always @* begin v3 = (s ? (v1 | {a[0],b[7:1]}) : (((v1 & 10) > a) ? v1 : 3)); if (((~a) != v2)) v3[3:0] = {a[0],b[7:1]}; v3[n] = ((a | b) > v1); end
 wire [7:0] v4 = v2; wire [7:0] u4 = v2;
 reg [7:0] v5; always_latch if (s) v5 = b;
 assign o_v1 = v1;
 assign o_v2 = v2;
 assign o_v3 = v3;
 assign o_v4 = v4;
 assign o_u4 = u4;
 assign o_v5 = v5;
endmodule
module subc_520000103 #(parameter W=8, K=0)(input clk, input [W-1:0] d, input e, output [W-1:0] q); generate if (K==0) assign q = e ? d : ~d; else if (K==1) begin reg [W-1:0] r; always @(posedge clk) if (e) r <= d; assign q = r; end else begin reg [W-1:0] r [0:K-1]; integer i; always @(posedge clk) begin r[0] <= d; for (i=1;i<K;i=i+1) r[i] <= r[i-1] + e; end assign q = r[K-1]; end endgenerate endmodule
