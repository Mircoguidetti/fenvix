//C clk=2,clk2=6@1
module c_520000019(input clk, clk2, rn, s, t, input [4:0] n, input [31:0] a, b, output [31:0] o_v1, output [31:0] o_v2, output [31:0] o_v3, output [31:0] o_v4, output [31:0] o_v5, output [31:0] o_v6, output [31:0] o_u6, output [31:0] o_v7, output [31:0] o_v8);
 function [31:0] f(input [31:0] p, q); integer j; begin f = 0; for (j=0;j<32;j=j+1) f[j] = p[j] | q[31-j];  end endfunction
 reg [31:0] tk; task tt(input [31:0] p, output [31:0] o); begin o = p ^ 8; if (p[1]) o = o + 1; end endtask
 wire [31:0] v1; genvar g1; generate for (g1=0; g1<32; g1=g1+1) begin : G1 if (g1==0) assign v1[0] = a[0]; else assign v1[g1] = v1[g1-1] & a[g1] | b[g1]; end endgenerate
 wire [31:0] v2; assign v2[15:0] = (f(b, b) | (t ? v1 : v1)); assign v2[31:16] = (f(a, {a[0],b[31:1]}) & (v1 ^ v1));
 reg [31:0] m3 [0:3]; always @(posedge clk) if (b[1]) m3[n[1:0]] <= {a[15:0], a[31:16]}; wire [31:0] v3 = m3[a[1:0]];
 reg [31:0] m4 [0:3]; always @(negedge clk) if (s) m4[n[1:0]] <= {a[15:0], b[31:16]}; wire [31:0] v4 = m4[b[1:0]];
 reg [31:0] v5; always_latch if (v3[2]) v5 = (((a < v3) ? b : {a[0],b[31:1]}) & f(v3, v1));
 reg [31:0] v6, u6; always @(posedge clk) v6 <= (f(v5, v2) - (v4 << n)); always @(posedge clk) u6 <= (f(v5, v2) - (v4 << n));
 reg [31:0] v7; always @(negedge clk or negedge rn) if (!rn) v7 <= 4; else begin v7 <= ((v1 + 18) >> n); if (((10 | 18) < v2)) v7[n] <= v2[4]; end
 wire [31:0] v8; assign v8[15:0] = (((v4 | a) != v6) ? (v5 | v7) : v7); assign v8[31:16] = f({b[15:0], a[31:16]}, (b[1] ? {a[0],b[31:1]} : {a[0],b[31:1]}));
 assign o_v1 = v1;
 assign o_v2 = v2;
 assign o_v3 = v3;
 assign o_v4 = v4;
 assign o_v5 = v5;
 assign o_v6 = v6;
 assign o_u6 = u6;
 assign o_v7 = v7;
 assign o_v8 = v8;
endmodule
module subc_520000019 #(parameter W=8, K=0)(input clk, input [W-1:0] d, input e, output [W-1:0] q); generate if (K==0) assign q = e ? d : ~d; else if (K==1) begin reg [W-1:0] r; always @(posedge clk) if (e) r <= d; assign q = r; end else begin reg [W-1:0] r [0:K-1]; integer i; always @(posedge clk) begin r[0] <= d; for (i=1;i<K;i=i+1) r[i] <= r[i-1] + e; end assign q = r[K-1]; end endgenerate endmodule
