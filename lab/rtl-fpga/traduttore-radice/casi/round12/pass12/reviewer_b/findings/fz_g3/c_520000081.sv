//C clk=2,clk2=6@1
module c_520000081(input clk, clk2, rn, s, t, input [1:0] n, input [3:0] a, b, output [3:0] o_v1, output [3:0] o_u1, output [3:0] o_v2, output [3:0] o_v3, output [3:0] o_v4, output [3:0] o_v5, output [3:0] o_v6, output [3:0] o_v7, output [3:0] o_v8, output [3:0] o_u8, output [3:0] o_v9);
 function [3:0] f(input [3:0] p, q); integer j; begin f = 0; for (j=0;j<4;j=j+1) f[j] = p[j] ^ q[3-j];  end endfunction
 reg [3:0] tk; task tt(input [3:0] p, output [3:0] o); begin o = p ^ 8; if (p[1]) o = o + 1; end endtask
 reg [3:0] v1, u1; always @(negedge clk) v1 <= f(((({a[0],b[3:1]} - b) > {a[0],b[3:1]}) ? 17 : {a[0],b[3:1]}), ({a[0],b[3:1]} ^ {a[0],b[3:1]})); always @(negedge clk) u1 <= f(((({a[0],b[3:1]} - b) > {a[0],b[3:1]}) ? 17 : {a[0],b[3:1]}), ({a[0],b[3:1]} ^ {a[0],b[3:1]}));
 reg [3:0] v2; always_latch if (s) v2 = 14;
 wire [3:0] v3; genvar g3; generate for (g3=0; g3<4; g3=g3+1) begin : G3 reg q; always @(posedge clk) q <= a[g3] ^ s; assign v3[g3] = q; end endgenerate
 reg [3:0] v4; always_latch if (b[1]) v4 = v1;
 wire [3:0] v5; genvar g5; generate for (g5=0; g5<4; g5=g5+1) begin : G5 if (g5==0) assign v5[0] = t; else assign v5[g5] = v5[g5-1] & a[g5] | b[g5]; end endgenerate
 reg [3:0] v6; always @* begin tt(f(b, b), v6); if (v1[1]) tt(v6, v6); end
 wire [3:0] v7; genvar g7; generate for (g7=0; g7<4; g7=g7+1) begin : G7 assign v7[g7] = v6[g7] ^ b[3-g7]; end endgenerate
 reg [3:0] v8, u8; always @(posedge clk2) v8 <= (v3[0] ? (v5 << 2) : (v2 >> 2)); always @(posedge clk2) u8 <= (v3[0] ? (v5 << 2) : (v2 >> 2));
 reg [3:0] v9; always @* begin tt((~13), v9); if (v6[0]) tt(v9, v9); end
 assign o_v1 = v1;
 assign o_u1 = u1;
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
module subc_520000081 #(parameter W=8, K=0)(input clk, input [W-1:0] d, input e, output [W-1:0] q); generate if (K==0) assign q = e ? d : ~d; else if (K==1) begin reg [W-1:0] r; always @(posedge clk) if (e) r <= d; assign q = r; end else begin reg [W-1:0] r [0:K-1]; integer i; always @(posedge clk) begin r[0] <= d; for (i=1;i<K;i=i+1) r[i] <= r[i-1] + e; end assign q = r[K-1]; end endgenerate endmodule
