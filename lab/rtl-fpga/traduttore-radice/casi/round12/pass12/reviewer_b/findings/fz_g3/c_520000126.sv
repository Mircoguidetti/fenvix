//C clk=2,clk2=6@1
module c_520000126(input clk, clk2, rn, s, t, input [4:0] n, input [39:0] a, b, output [39:0] o_v1, output [39:0] o_v2, output [39:0] o_v3, output [39:0] o_u3, output [39:0] o_v4, output [39:0] o_v5, output [39:0] o_v6, output [39:0] o_u6, output [39:0] o_v7);
 function [39:0] f(input [39:0] p, q); integer j; begin f = 0; for (j=0;j<40;j=j+1) f[j] = p[j] ^ q[39-j];  end endfunction
 reg [39:0] tk; task tt(input [39:0] p, output [39:0] o); begin o = p ^ 3; if (p[1]) o = o + 1; end endtask
 reg [39:0] v1; always @* begin v1 = ((b & a) - f(a, b)); if ((a == b)) v1[19:0] = {a[19:0], a[39:20]}; v1[n] = b[1]; end
 wire [39:0] v2; assign v2[19:0] = v1; assign v2[39:20] = {a[19:0], b[39:20]};
 reg [39:0] v3, u3; always @(posedge clk) begin u3 = ((a != {a[0],b[39:1]}) ? (~b) : v1); if (b[1]) u3 = u3 + (a + a); v3 <= u3 + v3; end
 reg [39:0] v4, u4; always @(posedge clk) begin u4 = (f(a, v1) << n[1:0]); if (v1[4]) u4 = u4 + {a[19:0], a[39:20]}; v4 <= u4 & v4; end
 reg [39:0] v5; always @(posedge clk or negedge rn) if (!rn) v5 <= 2; else begin v5 <= ({a[19:0], b[39:20]} | f(v1, v4)); if (t) v5[n] <= ((a & 17) > v4); end
 wire [39:0] v6 = v1; wire [39:0] u6 = v1;
 reg [39:0] v7; always @* if (v3[12]) v7 = ((v6 - v1) ^ (15 - 11)); else if (v3[12]) v7 = f(v6, v6);
 assign o_v1 = v1;
 assign o_v2 = v2;
 assign o_v3 = v3;
 assign o_u3 = u3;
 assign o_v4 = v4;
 assign o_v5 = v5;
 assign o_v6 = v6;
 assign o_u6 = u6;
 assign o_v7 = v7;
endmodule
module subc_520000126 #(parameter W=8, K=0)(input clk, input [W-1:0] d, input e, output [W-1:0] q); generate if (K==0) assign q = e ? d : ~d; else if (K==1) begin reg [W-1:0] r; always @(posedge clk) if (e) r <= d; assign q = r; end else begin reg [W-1:0] r [0:K-1]; integer i; always @(posedge clk) begin r[0] <= d; for (i=1;i<K;i=i+1) r[i] <= r[i-1] + e; end assign q = r[K-1]; end endgenerate endmodule
