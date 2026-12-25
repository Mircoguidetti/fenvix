//C clk=2,clk2=6@1
module c_520000039(input clk, clk2, rn, s, t, input [4:0] n, input [39:0] a, b, output [39:0] o_v1, output [39:0] o_v2, output [39:0] o_v3, output [39:0] o_v4, output [39:0] o_v5, output [39:0] o_v6, output [39:0] o_v7, output [39:0] o_v8);
 function [39:0] f(input [39:0] p, q); integer j; begin f = 0; for (j=0;j<40;j=j+1) f[j] = p[j] | q[39-j]; f = f ^ (p >> 1); end endfunction
 reg [39:0] tk; task tt(input [39:0] p, output [39:0] o); begin o = p ^ 6; if (p[1]) o = o + 1; end endtask
 wire [39:0] v1; genvar g1; generate for (g1=0; g1<40; g1=g1+1) begin : G1 if (g1==0) assign v1[0] = a[0]; else assign v1[g1] = v1[g1-1] & a[g1] | b[g1]; end endgenerate
 reg [39:0] m2 [0:3]; always @(posedge clk2) if (((v1 ^ a) == v1)) m2[n[1:0]] <= ((18 - a) & ((f(a, b) > 1) ? v1 : b)); wire [39:0] v2 = m2[a[1:0]];
 wire [39:0] v3; assign v3[19:0] = (~(v2 << n[1:0])); assign v3[39:20] = b;
 wire [39:0] v4; assign v4[19:0] = ((v2 - b) ^ f(v3, v2)); assign v4[39:20] = ((((v1 | b) == v2) ? {a[0],b[39:1]} : v1) ^ (17 | b));
 reg [39:0] v5; always_latch if (a[0]) v5 = {a[19:0], a[39:20]};
 wire [39:0] v6; assign v6[19:0] = {a[19:0], b[39:20]}; assign v6[39:20] = ((v1 >> n) ^ {a[0],b[39:1]});
 reg [39:0] v7; always @(posedge clk or negedge rn) if (!rn) v7 <= 1; else begin v7 <= ((v1 & a) ^ (3 - v3)); if (v5[11]) v7[n] <= ((((b | v5) != v1) ? v5 : b) == v2); end
 wire [39:0] v8; genvar g8; generate for (g8=0; g8<40; g8=g8+1) begin : G8 if (g8==0) assign v8[0] = (v1 == v1); else assign v8[g8] = v8[g8-1] & a[g8] | b[g8]; end endgenerate
 assign o_v1 = v1;
 assign o_v2 = v2;
 assign o_v3 = v3;
 assign o_v4 = v4;
 assign o_v5 = v5;
 assign o_v6 = v6;
 assign o_v7 = v7;
 assign o_v8 = v8;
endmodule
module subc_520000039 #(parameter W=8, K=0)(input clk, input [W-1:0] d, input e, output [W-1:0] q); generate if (K==0) assign q = e ? d : ~d; else if (K==1) begin reg [W-1:0] r; always @(posedge clk) if (e) r <= d; assign q = r; end else begin reg [W-1:0] r [0:K-1]; integer i; always @(posedge clk) begin r[0] <= d; for (i=1;i<K;i=i+1) r[i] <= r[i-1] + e; end assign q = r[K-1]; end endgenerate endmodule
