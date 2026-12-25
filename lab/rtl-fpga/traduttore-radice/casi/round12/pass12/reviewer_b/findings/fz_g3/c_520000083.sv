//C clk=2,clk2=6@1
module c_520000083(input clk, clk2, rn, s, t, input [1:0] n, input [3:0] a, b, output [3:0] o_v1, output [3:0] o_v2, output [3:0] o_v3, output [3:0] o_v4, output [3:0] o_v5, output [3:0] o_u5, output [3:0] o_v6, output [3:0] o_v7, output [3:0] o_v8, output [3:0] o_v9);
 function [3:0] f(input [3:0] p, q); integer j; begin f = 0; for (j=0;j<4;j=j+1) f[j] = p[j] & q[3-j];  end endfunction
 reg [3:0] tk; task tt(input [3:0] p, output [3:0] o); begin o = p ^ 1; if (p[1]) o = o + 1; end endtask
 wire [3:0] v1; assign v1[1:0] = ((3 - {a[0],b[3:1]}) ^ a); assign v1[3:2] = (a << n[1:0]);
 reg [3:0] v2; always @(posedge clk2 or negedge rn) if (!rn) v2 <= 0; else begin v2 <= ((b + v1) >> 1); if (b[1]) v2[n] <= v1[2]; end
 wire [3:0] v3; genvar g3; generate for (g3=0; g3<4; g3=g3+1) begin : G3 reg q; always @(posedge clk) q <= b[g3] ^ s; assign v3[g3] = q; end endgenerate
 reg [3:0] v4; always @* begin tt(a, v4); if (s) tt(v4, v4); end
 reg [3:0] v5, u5; always @(posedge clk) v5 <= ((v1 < v3) ? v1 : (t ? {a[0],b[3:1]} : v1)); always @(posedge clk) u5 <= ((v1 < v3) ? v1 : (t ? {a[0],b[3:1]} : v1));
 reg [3:0] v6; always @* begin tt(f(v4, v2), v6); if (((u5 | u5) != v4)) tt(v6, v6); end
 reg [3:0] v7; always @(posedge clk or negedge rn) if (!rn) v7 <= 0; else begin v7 <= {b[1:0], b[3:2]}; if ((f(v6, v3) < v3)) v7[n] <= ({a[1:0], b[3:2]} == v1); end
 reg [3:0] v8; always @* begin v8 = (((s ? v7 : v7) < v4) ? (13 >> n) : u5); if (v1[2]) v8[1:0] = {b[1:0], a[3:2]}; v8[n] = ((16 % 3) < b); end
 reg [3:0] v9; always @* begin tt((v5 & v2), v9); if ((16 != v7)) tt(v9, v9); end
 assign o_v1 = v1;
 assign o_v2 = v2;
 assign o_v3 = v3;
 assign o_v4 = v4;
 assign o_v5 = v5;
 assign o_u5 = u5;
 assign o_v6 = v6;
 assign o_v7 = v7;
 assign o_v8 = v8;
 assign o_v9 = v9;
endmodule
module subc_520000083 #(parameter W=8, K=0)(input clk, input [W-1:0] d, input e, output [W-1:0] q); generate if (K==0) assign q = e ? d : ~d; else if (K==1) begin reg [W-1:0] r; always @(posedge clk) if (e) r <= d; assign q = r; end else begin reg [W-1:0] r [0:K-1]; integer i; always @(posedge clk) begin r[0] <= d; for (i=1;i<K;i=i+1) r[i] <= r[i-1] + e; end assign q = r[K-1]; end endgenerate endmodule
