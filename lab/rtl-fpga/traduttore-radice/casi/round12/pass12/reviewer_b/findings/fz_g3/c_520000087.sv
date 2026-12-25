//C clk=2,clk2=6@1
module c_520000087(input clk, clk2, rn, s, t, input [3:0] n, input [15:0] a, b, output [15:0] o_v1, output [15:0] o_v2, output [15:0] o_v3, output [15:0] o_v4, output [15:0] o_v5);
 function [15:0] f(input [15:0] p, q); integer j; begin f = 0; for (j=0;j<16;j=j+1) f[j] = p[j] | q[15-j];  end endfunction
 reg [15:0] tk; task tt(input [15:0] p, output [15:0] o); begin o = p ^ 5; if (p[1]) o = o + 1; end endtask
 wire [15:0] v1; assign v1[7:0] = (a[0] ? f({a[0],b[15:1]}, b) : {a[0],b[15:1]}); assign v1[15:8] = ((({b[7:0], a[15:8]} < {a[0],b[15:1]}) ? a : a) ^ {b[7:0], b[15:8]});
 reg [15:0] v2; always @* if (s) v2 = ((f(v1, 16) != {a[0],b[15:1]}) ? {b[7:0], b[15:8]} : (b | v1)); else if (((a & 5) != {a[0],b[15:1]})) v2 = (v1 & b);
 reg [15:0] v3; always @(posedge clk or negedge rn) if (!rn) v3 <= 4; else begin v3 <= ((f(16, v1) == v2) ? (v1 << 1) : (3 % b)); if ((v2 < b)) v3[n] <= v2[11]; end
 reg [15:0] v4; always @(posedge clk2 or negedge rn) if (!rn) v4 <= 1; else begin v4 <= (~(v2 + v3)); if (a[0]) v4[n] <= ((v2 + v1) > v3); end
 reg [15:0] v5; always @* begin tt((v2 + b), v5); if (v4[9]) tt(v5, v5); end
 assign o_v1 = v1;
 assign o_v2 = v2;
 assign o_v3 = v3;
 assign o_v4 = v4;
 assign o_v5 = v5;
endmodule
module subc_520000087 #(parameter W=8, K=0)(input clk, input [W-1:0] d, input e, output [W-1:0] q); generate if (K==0) assign q = e ? d : ~d; else if (K==1) begin reg [W-1:0] r; always @(posedge clk) if (e) r <= d; assign q = r; end else begin reg [W-1:0] r [0:K-1]; integer i; always @(posedge clk) begin r[0] <= d; for (i=1;i<K;i=i+1) r[i] <= r[i-1] + e; end assign q = r[K-1]; end endgenerate endmodule
