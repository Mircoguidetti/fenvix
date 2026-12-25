//C clk=2,clk2=6@1
module c_530000014(input clk, clk2, rn, s, t, input [3:0] n, input [15:0] a, b, output [15:0] o_v1, output [15:0] o_u1, output [15:0] o_v2, output [15:0] o_u2, output [15:0] o_v3, output [15:0] o_v4, output [15:0] o_v5, output [15:0] o_u5);
 function [15:0] f(input [15:0] p, q); integer j; begin f = 0; for (j=0;j<16;j=j+1) f[j] = p[j] & q[15-j]; if (p[0]) f = f + q; end endfunction
 reg [15:0] tk; task tt(input [15:0] p, output [15:0] o); begin o = p ^ 6; if (p[1]) o = o + 1; end endtask
 reg [15:0] v1, u1; always @(negedge clk) begin u1 = ((b - {a[0],b[15:1]}) | {a[7:0], a[15:8]}); if (b[1]) u1 = u1 + (a + a); v1 <= u1 ^ v1; end
 wire [15:0] v2 = b; wire [15:0] u2 = b;
 wire [15:0] v3; subc_530000014 #(.W(16),.K(2)) i3(.clk(clk2), .d(({a[0],b[15:1]} + u1)), .e(a[0]), .q(v3));
 reg [15:0] v4; always @* if (s) v4 = (t ? (~u2) : (v3 ^ v1)); else if ((v3 > u2)) v4 = (16 | 10);
 wire [15:0] v5 = a; wire [15:0] u5 = a;
 assign o_v1 = v1;
 assign o_u1 = u1;
 assign o_v2 = v2;
 assign o_u2 = u2;
 assign o_v3 = v3;
 assign o_v4 = v4;
 assign o_v5 = v5;
 assign o_u5 = u5;
endmodule
module subc_530000014 #(parameter W=8, K=0)(input clk, input [W-1:0] d, input e, output [W-1:0] q); generate if (K==0) assign q = e ? d : ~d; else if (K==1) begin reg [W-1:0] r; always @(posedge clk) if (e) r <= d; assign q = r; end else begin reg [W-1:0] r [0:K-1]; integer i; always @(posedge clk) begin r[0] <= d; for (i=1;i<K;i=i+1) r[i] <= r[i-1] + e; end assign q = r[K-1]; end endgenerate endmodule
