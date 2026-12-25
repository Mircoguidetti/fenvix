//C clk=2,clk2=6@1
module c_520000135(input clk, clk2, rn, s, t, input [1:0] n, input [3:0] a, b, output [3:0] o_v1, output [3:0] o_u1, output [3:0] o_v2, output [3:0] o_v3, output [3:0] o_u3, output [3:0] o_v4, output [3:0] o_v5, output [3:0] o_v6, output [3:0] o_u6, output [3:0] o_v7);
 function [3:0] f(input [3:0] p, q); integer j; begin f = 0; for (j=0;j<4;j=j+1) f[j] = p[j] ^ q[3-j]; if (p[0]) f = f + q; end endfunction
 reg [3:0] tk; task tt(input [3:0] p, output [3:0] o); begin o = p ^ 5; if (p[1]) o = o + 1; end endtask
 reg [3:0] v1, u1; always @(posedge clk) begin u1 = a;  v1 <= u1 + v1; end
 reg [3:0] v2; always @(negedge clk or negedge rn) if (!rn) v2 <= 6; else begin v2 <= (({a[0],b[3:1]} << n[1:0]) % b); if (a[0]) v2[n] <= ((5 >> 1) == {a[0],b[3:1]}); end
 reg [3:0] v3, u3; always @(negedge clk) begin u3 = (f({a[0],b[3:1]}, {a[0],b[3:1]}) >> 2); if (b[1]) u3 = u3 + (b - v2); v3 <= u3 + v3; end
 wire [3:0] v4; assign v4[1:0] = ((~v3) - (v3 - v1)); assign v4[3:2] = {a[1:0], b[3:2]};
 reg [3:0] v5; always_latch if (v3[3]) v5 = ((((v2 ^ b) == u1) ? v3 : 18) + f(v1, b));
 reg [3:0] v6, u6; always @(posedge clk2) v6 <= (v1 + 12); always @(posedge clk2) u6 <= (v1 + 12);
 reg [3:0] m7 [0:3]; always @(posedge clk) if ((u6 == a)) m7[n[1:0]] <= v6; wire [3:0] v7 = m7[a[1:0]];
 assign o_v1 = v1;
 assign o_u1 = u1;
 assign o_v2 = v2;
 assign o_v3 = v3;
 assign o_u3 = u3;
 assign o_v4 = v4;
 assign o_v5 = v5;
 assign o_v6 = v6;
 assign o_u6 = u6;
 assign o_v7 = v7;
endmodule
module subc_520000135 #(parameter W=8, K=0)(input clk, input [W-1:0] d, input e, output [W-1:0] q); generate if (K==0) assign q = e ? d : ~d; else if (K==1) begin reg [W-1:0] r; always @(posedge clk) if (e) r <= d; assign q = r; end else begin reg [W-1:0] r [0:K-1]; integer i; always @(posedge clk) begin r[0] <= d; for (i=1;i<K;i=i+1) r[i] <= r[i-1] + e; end assign q = r[K-1]; end endgenerate endmodule
