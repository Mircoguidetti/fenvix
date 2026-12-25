//C clk=2,clk2=6@1
module c_520000074(input clk, clk2, rn, s, t, input [2:0] n, input [7:0] a, b, output [7:0] o_v1, output [7:0] o_v2, output [7:0] o_v3, output [7:0] o_v4, output [7:0] o_v5, output [7:0] o_v6, output [7:0] o_v7, output [7:0] o_v8, output [7:0] o_u8, output [7:0] o_v9);
 function [7:0] f(input [7:0] p, q); integer j; begin f = 0; for (j=0;j<8;j=j+1) f[j] = p[j] & q[7-j]; f = f ^ (p >> 1); end endfunction
 reg [7:0] tk; task tt(input [7:0] p, output [7:0] o); begin o = p ^ 4; if (p[1]) o = o + 1; end endtask
 wire [7:0] v1; genvar g1; generate for (g1=0; g1<8; g1=g1+1) begin : G1 reg q; always @(posedge clk) q <= b[g1] ^ s; assign v1[g1] = q; end endgenerate
 reg [7:0] v2; always_latch if (a[0]) v2 = (({a[0],b[7:1]} > v1) ? (((v1 / 3) < {a[0],b[7:1]}) ? b : a) : {b[3:0], a[7:4]});
 reg [7:0] m3 [0:3]; always @(posedge clk2) if (v1[5]) m3[n[1:0]] <= (((v2 & 11) == v2) ? (a | v2) : f(v2, {a[0],b[7:1]})); wire [7:0] v3 = m3[a[1:0]];
 reg [7:0] v4; always @(posedge clk or negedge rn) if (!rn) v4 <= 1; else begin v4 <= (~(v1 + a)); if ((v2 != v2)) v4[n] <= ((~b) > v2); end
 wire [7:0] v5; assign v5[3:0] = (14 >> n[1:0]); assign v5[7:4] = ((v1 - 0) & v1);
 wire [7:0] v6; subc_520000074 #(.W(8),.K(2)) i6(.clk(clk2), .d((b | v3)), .e(t), .q(v6));
 reg [7:0] v7; always_latch if (v2[4]) v7 = ((v4 - v6) & v3);
 reg [7:0] v8, u8; always @(posedge clk) begin u8 = (f(3, v5) + (v7 ^ 8)); if ((({a[0],b[7:1]} & v7) > v3)) u8 = u8 + 10; v8 <= u8 + v8; end
 wire [7:0] v9; genvar g9; generate for (g9=0; g9<8; g9=g9+1) begin : G9 reg q; always @(posedge clk) q <= a[g9] ^ s; assign v9[g9] = q; end endgenerate
 assign o_v1 = v1;
 assign o_v2 = v2;
 assign o_v3 = v3;
 assign o_v4 = v4;
 assign o_v5 = v5;
 assign o_v6 = v6;
 assign o_v7 = v7;
 assign o_v8 = v8;
 assign o_u8 = u8;
 assign o_v9 = v9;
endmodule
module subc_520000074 #(parameter W=8, K=0)(input clk, input [W-1:0] d, input e, output [W-1:0] q); generate if (K==0) assign q = e ? d : ~d; else if (K==1) begin reg [W-1:0] r; always @(posedge clk) if (e) r <= d; assign q = r; end else begin reg [W-1:0] r [0:K-1]; integer i; always @(posedge clk) begin r[0] <= d; for (i=1;i<K;i=i+1) r[i] <= r[i-1] + e; end assign q = r[K-1]; end endgenerate endmodule
