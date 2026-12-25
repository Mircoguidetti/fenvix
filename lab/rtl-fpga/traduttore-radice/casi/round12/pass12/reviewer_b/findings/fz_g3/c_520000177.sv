//C clk=2,clk2=6@1
module c_520000177(input clk, clk2, rn, s, t, input [4:0] n, input [31:0] a, b, output [31:0] o_v1, output [31:0] o_v2, output [31:0] o_v3, output [31:0] o_v4, output [31:0] o_v5, output [31:0] o_v6, output [31:0] o_v7, output [31:0] o_v8);
 function [31:0] f(input [31:0] p, q); integer j; begin f = 0; for (j=0;j<32;j=j+1) f[j] = p[j] & q[31-j]; f = f ^ (p >> 1); end endfunction
 reg [31:0] tk; task tt(input [31:0] p, output [31:0] o); begin o = p ^ 5; if (p[1]) o = o + 1; end endtask
 wire [31:0] v1; genvar g1; generate for (g1=0; g1<32; g1=g1+1) begin : G1 assign v1[g1] = a[g1] ^ a[31-g1]; end endgenerate
 reg [31:0] m2 [0:3]; always @(posedge clk) if (((s ? b : 7) < v1)) m2[n[1:0]] <= {a[0],b[31:1]}; wire [31:0] v2 = m2[b[1:0]];
 reg [31:0] m3 [0:3]; always @(negedge clk) if (v2[5]) m3[n[1:0]] <= ((((v1 & a) < v2) ? b : b) >> n[1:0]); wire [31:0] v3 = m3[a[1:0]];
 wire [31:0] v4; assign v4[15:0] = ((v3 | v3) + ((f(v2, b) < v3) ? {a[0],b[31:1]} : v2)); assign v4[31:16] = f((v2 ^ v3), {b[15:0], a[31:16]});
 wire [31:0] v5; assign v5[15:0] = ((b[1] ? v4 : v1) << 1); assign v5[31:16] = {b[15:0], b[31:16]};
 reg [31:0] v6, u6; always @(posedge clk) begin u6 = ((a - v5) ^ (v4 - v1));  v6 <= u6 ^ v6; end
 wire [31:0] v7; genvar g7; generate for (g7=0; g7<32; g7=g7+1) begin : G7 reg q; always @(posedge clk) q <= a[g7] ^ s; assign v7[g7] = q; end endgenerate
 reg [31:0] v8; always @(posedge clk or negedge rn) if (!rn) v8 <= 8; else begin v8 <= v7; if (((v2 >> 1) > v5)) v8[n] <= (f(v4, v1) == v6); end
 assign o_v1 = v1;
 assign o_v2 = v2;
 assign o_v3 = v3;
 assign o_v4 = v4;
 assign o_v5 = v5;
 assign o_v6 = v6;
 assign o_v7 = v7;
 assign o_v8 = v8;
endmodule
module subc_520000177 #(parameter W=8, K=0)(input clk, input [W-1:0] d, input e, output [W-1:0] q); generate if (K==0) assign q = e ? d : ~d; else if (K==1) begin reg [W-1:0] r; always @(posedge clk) if (e) r <= d; assign q = r; end else begin reg [W-1:0] r [0:K-1]; integer i; always @(posedge clk) begin r[0] <= d; for (i=1;i<K;i=i+1) r[i] <= r[i-1] + e; end assign q = r[K-1]; end endgenerate endmodule
