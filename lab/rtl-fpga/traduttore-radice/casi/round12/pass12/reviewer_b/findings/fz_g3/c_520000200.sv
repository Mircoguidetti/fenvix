//C clk=2,clk2=6@1
module c_520000200(input clk, clk2, rn, s, t, input [4:0] n, input [31:0] a, b, output [31:0] o_v1, output [31:0] o_u1, output [31:0] o_v2, output [31:0] o_v3, output [31:0] o_v4, output [31:0] o_v5, output [31:0] o_v6);
 function [31:0] f(input [31:0] p, q); integer j; begin f = 0; for (j=0;j<32;j=j+1) f[j] = p[j] & q[31-j]; if (p[0]) f = f + q; end endfunction
 reg [31:0] tk; task tt(input [31:0] p, output [31:0] o); begin o = p ^ 0; if (p[1]) o = o + 1; end endtask
 reg [31:0] v1, u1; always @(posedge clk2) begin u1 = (({a[0],b[31:1]} + {a[0],b[31:1]}) & f(a, {a[0],b[31:1]}));  v1 <= u1 & v1; end
 wire [31:0] v2; subc_520000200 #(.W(32),.K(0)) i2(.clk(clk2), .d((v1 ^ a)), .e(b[1]), .q(v2));
 reg [31:0] v3; always @* if (((v1 % b) < v2)) v3 = f((a + b), u1); else if ((u1 > a)) v3 = {a[15:0], b[31:16]};
 wire [31:0] v4; assign v4[15:0] = (({a[0],b[31:1]} ^ v1) ^ (v1 - u1)); assign v4[31:16] = (v2 % b);
 reg [31:0] v5; always_latch if (s) v5 = ((a + v3) >> 2);
 reg [31:0] v6; always @(posedge clk or negedge rn) if (!rn) v6 <= 5; else begin v6 <= (f(v4, v2) | u1); if (t) v6[n] <= v3[7]; end
 assign o_v1 = v1;
 assign o_u1 = u1;
 assign o_v2 = v2;
 assign o_v3 = v3;
 assign o_v4 = v4;
 assign o_v5 = v5;
 assign o_v6 = v6;
endmodule
module subc_520000200 #(parameter W=8, K=0)(input clk, input [W-1:0] d, input e, output [W-1:0] q); generate if (K==0) assign q = e ? d : ~d; else if (K==1) begin reg [W-1:0] r; always @(posedge clk) if (e) r <= d; assign q = r; end else begin reg [W-1:0] r [0:K-1]; integer i; always @(posedge clk) begin r[0] <= d; for (i=1;i<K;i=i+1) r[i] <= r[i-1] + e; end assign q = r[K-1]; end endgenerate endmodule
