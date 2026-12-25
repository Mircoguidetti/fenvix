//C clk=2,clk2=6@1
module c_520000160(input clk, clk2, rn, s, t, input [3:0] n, input [15:0] a, b, output [15:0] o_v1, output [15:0] o_v2, output [15:0] o_v3, output [15:0] o_v4, output [15:0] o_v5, output [15:0] o_v6);
 function [15:0] f(input [15:0] p, q); integer j; begin f = 0; for (j=0;j<16;j=j+1) f[j] = p[j] ^ q[15-j];  end endfunction
 reg [15:0] tk; task tt(input [15:0] p, output [15:0] o); begin o = p ^ 8; if (p[1]) o = o + 1; end endtask
 reg [15:0] v1; always_latch if (t) v1 = {b[7:0], a[15:8]};
 wire [15:0] v2; genvar g2; generate for (g2=0; g2<16; g2=g2+1) begin : G2 if (g2==0) assign v2[0] = ((v1 + v1) == a); else assign v2[g2] = v2[g2-1] & a[g2] | b[g2]; end endgenerate
 wire [15:0] v3; genvar g3; generate for (g3=0; g3<16; g3=g3+1) begin : G3 if (g3==0) assign v3[0] = ((~v2) == v2); else assign v3[g3] = v3[g3-1] & a[g3] | b[g3]; end endgenerate
 wire [15:0] v4; assign v4[7:0] = b; assign v4[15:8] = f((9 & v1), {a[7:0], a[15:8]});
 reg [15:0] v5, u5; always @(negedge clk) begin u5 = ({a[7:0], b[15:8]} | f(v2, v2)); if (a[0]) u5 = u5 + (v1 & v2); v5 <= u5 ^ v5; end
 reg [15:0] v6; always @* begin v6 = ((~a) & (v3 / b)); if (v2[13]) v6[7:0] = (v2 - b); v6[n] = v1[0]; end
 assign o_v1 = v1;
 assign o_v2 = v2;
 assign o_v3 = v3;
 assign o_v4 = v4;
 assign o_v5 = v5;
 assign o_v6 = v6;
endmodule
module subc_520000160 #(parameter W=8, K=0)(input clk, input [W-1:0] d, input e, output [W-1:0] q); generate if (K==0) assign q = e ? d : ~d; else if (K==1) begin reg [W-1:0] r; always @(posedge clk) if (e) r <= d; assign q = r; end else begin reg [W-1:0] r [0:K-1]; integer i; always @(posedge clk) begin r[0] <= d; for (i=1;i<K;i=i+1) r[i] <= r[i-1] + e; end assign q = r[K-1]; end endgenerate endmodule
