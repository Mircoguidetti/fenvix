//C clk=2,clk2=6@1
module c_520000108(input clk, clk2, rn, s, t, input [4:0] n, input [39:0] a, b, output [39:0] o_v1, output [39:0] o_v2, output [39:0] o_v3, output [39:0] o_v4, output [39:0] o_u4, output [39:0] o_v5);
 function [39:0] f(input [39:0] p, q); integer j; begin f = 0; for (j=0;j<40;j=j+1) f[j] = p[j] & q[39-j];  end endfunction
 reg [39:0] tk; task tt(input [39:0] p, output [39:0] o); begin o = p ^ 2; if (p[1]) o = o + 1; end endtask
 reg [39:0] v1; always @* begin v1 = (s ? (6 & a) : f({a[0],b[39:1]}, b)); if (s) v1[19:0] = {a[19:0], a[39:20]}; v1[n] = ({a[19:0], a[39:20]} != b); end
 reg [39:0] v2; always @* if (b[1]) v2 = ((f(a, b) == a) ? (a << 1) : (s ? v1 : v1)); else if ((a == b)) v2 = (a + a);
 reg [39:0] m3 [0:3]; always @(posedge clk2) if (((v1 + 7) < {a[0],b[39:1]})) m3[n[1:0]] <= ((v2 >> n[1:0]) << n); wire [39:0] v3 = m3[b[1:0]];
 reg [39:0] v4, u4; always @(negedge clk) v4 <= v3; always @(negedge clk) u4 <= v3;
 reg [39:0] v5; always @(negedge clk or negedge rn) if (!rn) v5 <= 4; else begin v5 <= ((f(4, a) < b) ? b : (v3 + v3)); if (((v4 & v2) == 11)) v5[n] <= ((v2 & v1) == v1); end
 assign o_v1 = v1;
 assign o_v2 = v2;
 assign o_v3 = v3;
 assign o_v4 = v4;
 assign o_u4 = u4;
 assign o_v5 = v5;
endmodule
module subc_520000108 #(parameter W=8, K=0)(input clk, input [W-1:0] d, input e, output [W-1:0] q); generate if (K==0) assign q = e ? d : ~d; else if (K==1) begin reg [W-1:0] r; always @(posedge clk) if (e) r <= d; assign q = r; end else begin reg [W-1:0] r [0:K-1]; integer i; always @(posedge clk) begin r[0] <= d; for (i=1;i<K;i=i+1) r[i] <= r[i-1] + e; end assign q = r[K-1]; end endgenerate endmodule
