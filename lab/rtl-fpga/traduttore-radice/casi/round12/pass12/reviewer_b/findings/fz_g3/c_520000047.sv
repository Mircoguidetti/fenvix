//C clk=2,clk2=6@1
module c_520000047(input clk, clk2, rn, s, t, input [4:0] n, input [39:0] a, b, output [39:0] o_v1, output [39:0] o_v2, output [39:0] o_v3, output [39:0] o_v4, output [39:0] o_u4, output [39:0] o_v5, output [39:0] o_v6, output [39:0] o_u6, output [39:0] o_v7);
 function [39:0] f(input [39:0] p, q); integer j; begin f = 0; for (j=0;j<40;j=j+1) f[j] = p[j] ^ q[39-j];  end endfunction
 reg [39:0] tk; task tt(input [39:0] p, output [39:0] o); begin o = p ^ 8; if (p[1]) o = o + 1; end endtask
 reg [39:0] v1; always @(negedge clk or negedge rn) if (!rn) v1 <= 5; else begin v1 <= (~(~a)); if (s) v1[n] <= t; end
 reg [39:0] v2; always @* begin v2 = (({a[19:0], b[39:20]} == v1) ? (b & v1) : ({a[0],b[39:1]} + {a[0],b[39:1]})); if (((v1 ^ v1) != b)) v2[19:0] = (a - 19); v2[n] = t; end
 reg [39:0] v3, u3; always @(posedge clk2) begin u3 = {a[19:0], b[39:20]}; if (a[0]) u3 = u3 + ({a[0],b[39:1]} ^ 0); v3 <= u3 & v3; end
 reg [39:0] v4, u4; always @(negedge clk) v4 <= ((v2 != v2) ? (v2 / b) : f(v1, v2)); always @(negedge clk) u4 <= ((v2 != v2) ? (v2 / b) : f(v1, v2));
 reg [39:0] v5; always @* if (v1[35]) v5 = (~u4); else if (((v1 + v4) == v4)) v5 = (v3 & v4);
 reg [39:0] v6, u6; always @(posedge clk2) v6 <= u4; always @(posedge clk2) u6 <= u4;
 wire [39:0] v7; subc_520000047 #(.W(40),.K(2)) i7(.clk(clk), .d((u4 & v1)), .e(s), .q(v7));
 assign o_v1 = v1;
 assign o_v2 = v2;
 assign o_v3 = v3;
 assign o_v4 = v4;
 assign o_u4 = u4;
 assign o_v5 = v5;
 assign o_v6 = v6;
 assign o_u6 = u6;
 assign o_v7 = v7;
endmodule
module subc_520000047 #(parameter W=8, K=0)(input clk, input [W-1:0] d, input e, output [W-1:0] q); generate if (K==0) assign q = e ? d : ~d; else if (K==1) begin reg [W-1:0] r; always @(posedge clk) if (e) r <= d; assign q = r; end else begin reg [W-1:0] r [0:K-1]; integer i; always @(posedge clk) begin r[0] <= d; for (i=1;i<K;i=i+1) r[i] <= r[i-1] + e; end assign q = r[K-1]; end endgenerate endmodule
