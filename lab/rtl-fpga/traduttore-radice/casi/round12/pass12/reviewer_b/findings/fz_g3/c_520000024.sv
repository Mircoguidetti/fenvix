//C clk=2,clk2=6@1
module c_520000024(input clk, clk2, rn, s, t, input [4:0] n, input [31:0] a, b, output [31:0] o_v1, output [31:0] o_v2, output [31:0] o_v3, output [31:0] o_v4, output [31:0] o_v5, output [31:0] o_u5, output [31:0] o_v6, output [31:0] o_v7, output [31:0] o_v8, output [31:0] o_u8, output [31:0] o_v9);
 function [31:0] f(input [31:0] p, q); integer j; begin f = 0; for (j=0;j<32;j=j+1) f[j] = p[j] & q[31-j]; f = f ^ (p >> 1); end endfunction
 reg [31:0] tk; task tt(input [31:0] p, output [31:0] o); begin o = p ^ 1; if (p[1]) o = o + 1; end endtask
 reg [31:0] v1; always_latch if (b[1]) v1 = (b[1] ? (a | b) : (a >> 2));
 reg [31:0] m2 [0:3]; always @(negedge clk) if (s) m2[n[1:0]] <= (({a[0],b[31:1]} > b) ? b : ({a[0],b[31:1]} | v1)); wire [31:0] v2 = m2[b[1:0]];
 reg [31:0] v3; always_latch if (v2[27]) v3 = ((11 + a) ^ (a + 2));
 wire [31:0] v4; assign v4[15:0] = ((a + v3) ^ v1); assign v4[31:16] = (t ? (v1 ^ b) : (v3 + v3));
 reg [31:0] v5, u5; always @(posedge clk2) begin u5 = f((8 + v1), v3); if (v4[12]) u5 = u5 + (b & v2); v5 <= u5 & v5; end
 reg [31:0] v6, u6; always @(posedge clk) begin u6 = ((b >> n) | {b[15:0], a[31:16]});  v6 <= u6 ^ v6; end
 wire [31:0] v7; assign v7[15:0] = ((v3 >> 2) & v1); assign v7[31:16] = (v2 | u5);
 wire [31:0] v8 = {b[15:0], b[31:16]}; wire [31:0] u8 = {b[15:0], b[31:16]};
 wire [31:0] v9; assign v9[15:0] = f(8, v7); assign v9[31:16] = f((b - a), (v8 - v3));
 assign o_v1 = v1;
 assign o_v2 = v2;
 assign o_v3 = v3;
 assign o_v4 = v4;
 assign o_v5 = v5;
 assign o_u5 = u5;
 assign o_v6 = v6;
 assign o_v7 = v7;
 assign o_v8 = v8;
 assign o_u8 = u8;
 assign o_v9 = v9;
endmodule
module subc_520000024 #(parameter W=8, K=0)(input clk, input [W-1:0] d, input e, output [W-1:0] q); generate if (K==0) assign q = e ? d : ~d; else if (K==1) begin reg [W-1:0] r; always @(posedge clk) if (e) r <= d; assign q = r; end else begin reg [W-1:0] r [0:K-1]; integer i; always @(posedge clk) begin r[0] <= d; for (i=1;i<K;i=i+1) r[i] <= r[i-1] + e; end assign q = r[K-1]; end endgenerate endmodule
