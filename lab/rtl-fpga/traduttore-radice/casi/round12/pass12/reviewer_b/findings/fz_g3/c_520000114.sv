//C clk=2,clk2=6@1
module c_520000114(input clk, clk2, rn, s, t, input [3:0] n, input [15:0] a, b, output [15:0] o_v1, output [15:0] o_v2, output [15:0] o_v3, output [15:0] o_v4, output [15:0] o_v5, output [15:0] o_v6, output [15:0] o_v7, output [15:0] o_v8);
 function [15:0] f(input [15:0] p, q); integer j; begin f = 0; for (j=0;j<16;j=j+1) f[j] = p[j] | q[15-j]; f = f ^ (p >> 1); end endfunction
 reg [15:0] tk; task tt(input [15:0] p, output [15:0] o); begin o = p ^ 0; if (p[1]) o = o + 1; end endtask
 reg [15:0] m1 [0:3]; always @(posedge clk2) if (a[0]) m1[n[1:0]] <= ((6 & b) >> 1); wire [15:0] v1 = m1[a[1:0]];
 reg [15:0] v2, u2; always @(negedge clk) begin u2 = {b[7:0], a[15:8]}; if (t) u2 = u2 + b; v2 <= u2 ^ v2; end
 wire [15:0] v3; assign v3[7:0] = (f(v2, v2) ^ 16); assign v3[15:8] = (({a[0],b[15:1]} | {a[0],b[15:1]}) - (~v2));
 wire [15:0] v4; assign v4[7:0] = (b % 3); assign v4[15:8] = ({a[7:0], a[15:8]} % 3);
 reg [15:0] v5, u5; always @(negedge clk) begin u5 = ({b[7:0], a[15:8]} | (v3 - v3)); if (((b >> n[1:0]) == 17)) u5 = u5 + {b[7:0], b[15:8]}; v5 <= u5 & v5; end
 wire [15:0] v6; genvar g6; generate for (g6=0; g6<16; g6=g6+1) begin : G6 if (g6==0) assign v6[0] = v3[10]; else assign v6[g6] = v6[g6-1] & a[g6] | b[g6]; end endgenerate
 reg [15:0] v7, u7; always @(posedge clk) begin u7 = (((~v3) != v1) ? (19 ^ {a[0],b[15:1]}) : (~v4));  v7 <= u7 ^ v7; end
 reg [15:0] v8, u8; always @(posedge clk2) begin u8 = ((v4 - v3) ^ f(v3, v7)); if (({b[7:0], b[15:8]} < v7)) u8 = u8 + (v7 >> 1); v8 <= u8 & v8; end
 assign o_v1 = v1;
 assign o_v2 = v2;
 assign o_v3 = v3;
 assign o_v4 = v4;
 assign o_v5 = v5;
 assign o_v6 = v6;
 assign o_v7 = v7;
 assign o_v8 = v8;
endmodule
module subc_520000114 #(parameter W=8, K=0)(input clk, input [W-1:0] d, input e, output [W-1:0] q); generate if (K==0) assign q = e ? d : ~d; else if (K==1) begin reg [W-1:0] r; always @(posedge clk) if (e) r <= d; assign q = r; end else begin reg [W-1:0] r [0:K-1]; integer i; always @(posedge clk) begin r[0] <= d; for (i=1;i<K;i=i+1) r[i] <= r[i-1] + e; end assign q = r[K-1]; end endgenerate endmodule
