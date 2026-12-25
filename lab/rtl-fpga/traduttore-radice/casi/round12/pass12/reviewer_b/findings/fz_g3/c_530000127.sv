//C clk=2,clk2=6@1
module c_530000127(input clk, clk2, rn, s, t, input [2:0] n, input [7:0] a, b, output [7:0] o_v1, output [7:0] o_u1, output [7:0] o_v2, output [7:0] o_v3, output [7:0] o_v4, output [7:0] o_v5, output [7:0] o_u5, output [7:0] o_v6, output [7:0] o_u6, output [7:0] o_v7);
 function [7:0] f(input [7:0] p, q); integer j; begin f = 0; for (j=0;j<8;j=j+1) f[j] = p[j] & q[7-j]; f = f ^ (p >> 1); end endfunction
 reg [7:0] tk; task tt(input [7:0] p, output [7:0] o); begin o = p ^ 0; if (p[1]) o = o + 1; end endtask
 reg [7:0] v1, u1; always @(posedge clk) begin u1 = f(f(17, {a[0],b[7:1]}), f(b, {a[0],b[7:1]}));  v1 <= u1 + v1; end
 wire [7:0] v2; subc_530000127 #(.W(8),.K(1)) i2(.clk(clk), .d((~u1)), .e(v1[0]), .q(v2));
 reg [7:0] v3; always_latch if (v1[0]) v3 = (v1[0] ? ((({a[0],b[7:1]} << n) != v1) ? b : v2) : (12 ^ v2));
 reg [7:0] v4; always_latch if (v3[1]) v4 = v3;
 reg [7:0] v5, u5; always @(posedge clk2) begin u5 = (f(13, v3) & v1);  v5 <= u5 + v5; end
 reg [7:0] v6, u6; always @(negedge clk) v6 <= (a[0] ? (v2 ^ v4) : 19); always @(negedge clk) u6 <= (a[0] ? (v2 ^ v4) : 19);
 wire [7:0] v7; genvar g7; generate for (g7=0; g7<8; g7=g7+1) begin : G7 reg q; always @(posedge clk) q <= b[g7] ^ s; assign v7[g7] = q; end endgenerate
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
module subc_530000127 #(parameter W=8, K=0)(input clk, input [W-1:0] d, input e, output [W-1:0] q); generate if (K==0) assign q = e ? d : ~d; else if (K==1) begin reg [W-1:0] r; always @(posedge clk) if (e) r <= d; assign q = r; end else begin reg [W-1:0] r [0:K-1]; integer i; always @(posedge clk) begin r[0] <= d; for (i=1;i<K;i=i+1) r[i] <= r[i-1] + e; end assign q = r[K-1]; end endgenerate endmodule
