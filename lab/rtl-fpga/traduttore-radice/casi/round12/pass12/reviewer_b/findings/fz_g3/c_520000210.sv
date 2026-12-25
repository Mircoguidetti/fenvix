//C clk=2,clk2=6@1
module c_520000210(input clk, clk2, rn, s, t, input [2:0] n, input [7:0] a, b, output [7:0] o_v1, output [7:0] o_v2, output [7:0] o_v3, output [7:0] o_u3, output [7:0] o_v4, output [7:0] o_v5, output [7:0] o_v6, output [7:0] o_u6);
 function [7:0] f(input [7:0] p, q); integer j; begin f = 0; for (j=0;j<8;j=j+1) f[j] = p[j] & q[7-j]; if (p[0]) f = f + q; end endfunction
 reg [7:0] tk; task tt(input [7:0] p, output [7:0] o); begin o = p ^ 8; if (p[1]) o = o + 1; end endtask
 reg [7:0] m1 [0:3]; always @(posedge clk) if (b[1]) m1[n[1:0]] <= ((a >> 1) ^ f(b, b)); wire [7:0] v1 = m1[b[1:0]];
 reg [7:0] v2; always @(posedge clk or negedge rn) if (!rn) v2 <= 3; else begin v2 <= f((v1 - v1), {a[0],b[7:1]}); if (s) v2[n] <= a[0]; end
 wire [7:0] v3 = ((a < v2) ? (a + {a[0],b[7:1]}) : (6 ^ v1)); wire [7:0] u3 = ((a < v2) ? (a + {a[0],b[7:1]}) : (6 ^ v1));
 wire [7:0] v4; genvar g4; generate for (g4=0; g4<8; g4=g4+1) begin : G4 if (g4==0) assign v4[0] = (a == v2); else assign v4[g4] = v4[g4-1] & a[g4] | b[g4]; end endgenerate
 wire [7:0] v5; genvar g5; generate for (g5=0; g5<8; g5=g5+1) begin : G5 assign v5[g5] = v4[g5] ^ a[7-g5]; end endgenerate
 reg [7:0] v6, u6; always @(posedge clk) begin u6 = (~(7 ^ v4)); if (((v1 ^ {a[0],b[7:1]}) < 14)) u6 = u6 + f({a[0],b[7:1]}, v4); v6 <= u6 & v6; end
 assign o_v1 = v1;
 assign o_v2 = v2;
 assign o_v3 = v3;
 assign o_u3 = u3;
 assign o_v4 = v4;
 assign o_v5 = v5;
 assign o_v6 = v6;
 assign o_u6 = u6;
endmodule
module subc_520000210 #(parameter W=8, K=0)(input clk, input [W-1:0] d, input e, output [W-1:0] q); generate if (K==0) assign q = e ? d : ~d; else if (K==1) begin reg [W-1:0] r; always @(posedge clk) if (e) r <= d; assign q = r; end else begin reg [W-1:0] r [0:K-1]; integer i; always @(posedge clk) begin r[0] <= d; for (i=1;i<K;i=i+1) r[i] <= r[i-1] + e; end assign q = r[K-1]; end endgenerate endmodule
