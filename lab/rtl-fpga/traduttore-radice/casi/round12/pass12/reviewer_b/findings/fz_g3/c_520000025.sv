//C clk=2,clk2=6@1
module c_520000025(input clk, clk2, rn, s, t, input [3:0] n, input [15:0] a, b, output [15:0] o_v1, output [15:0] o_v2, output [15:0] o_v3, output [15:0] o_v4, output [15:0] o_v5, output [15:0] o_v6, output [15:0] o_v7, output [15:0] o_u7, output [15:0] o_v8, output [15:0] o_v9, output [15:0] o_u9);
 function [15:0] f(input [15:0] p, q); integer j; begin f = 0; for (j=0;j<16;j=j+1) f[j] = p[j] & q[15-j];  end endfunction
 reg [15:0] tk; task tt(input [15:0] p, output [15:0] o); begin o = p ^ 5; if (p[1]) o = o + 1; end endtask
 reg [15:0] m1 [0:3]; always @(posedge clk) if (t) m1[n[1:0]] <= ((t ? a : b) ^ {a[7:0], b[15:8]}); wire [15:0] v1 = m1[a[1:0]];
 wire [15:0] v2; assign v2[7:0] = ((v1 % b) ^ (v1 + v1)); assign v2[15:8] = (({a[0],b[15:1]} - 10) + b);
 wire [15:0] v3; subc_520000025 #(.W(16),.K(0)) i3(.clk(clk), .d(a), .e(b[1]), .q(v3));
 reg [15:0] v4; always @(posedge clk or negedge rn) if (!rn) v4 <= 7; else begin v4 <= (v2 ^ (a - v2)); if (((a ^ 0) == 13)) v4[n] <= ((3 + v3) != {a[0],b[15:1]}); end
 wire [15:0] v5; subc_520000025 #(.W(16),.K(3)) i5(.clk(clk), .d((v2 | v2)), .e(v2[10]), .q(v5));
 reg [15:0] v6, u6; always @(posedge clk2) begin u6 = (v1 & (v3 & v1)); if (v1[9]) u6 = u6 + (14 / b); v6 <= u6 ^ v6; end
 reg [15:0] v7, u7; always @(negedge clk) begin u7 = b;  v7 <= u7 + v7; end
 wire [15:0] v8; genvar g8; generate for (g8=0; g8<16; g8=g8+1) begin : G8 if (g8==0) assign v8[0] = ((~v2) > u7); else assign v8[g8] = v8[g8-1] & a[g8] | b[g8]; end endgenerate
 reg [15:0] v9, u9; always @(posedge clk2) begin u9 = {b[7:0], b[15:8]}; if (v5[2]) u9 = u9 + (v8 - v3); v9 <= u9 & v9; end
 assign o_v1 = v1;
 assign o_v2 = v2;
 assign o_v3 = v3;
 assign o_v4 = v4;
 assign o_v5 = v5;
 assign o_v6 = v6;
 assign o_v7 = v7;
 assign o_u7 = u7;
 assign o_v8 = v8;
 assign o_v9 = v9;
 assign o_u9 = u9;
endmodule
module subc_520000025 #(parameter W=8, K=0)(input clk, input [W-1:0] d, input e, output [W-1:0] q); generate if (K==0) assign q = e ? d : ~d; else if (K==1) begin reg [W-1:0] r; always @(posedge clk) if (e) r <= d; assign q = r; end else begin reg [W-1:0] r [0:K-1]; integer i; always @(posedge clk) begin r[0] <= d; for (i=1;i<K;i=i+1) r[i] <= r[i-1] + e; end assign q = r[K-1]; end endgenerate endmodule
