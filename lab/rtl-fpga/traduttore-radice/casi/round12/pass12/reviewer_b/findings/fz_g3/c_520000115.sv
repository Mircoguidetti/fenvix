//C clk=2,clk2=6@1
module c_520000115(input clk, clk2, rn, s, t, input [3:0] n, input [15:0] a, b, output [15:0] o_v1, output [15:0] o_v2, output [15:0] o_v3, output [15:0] o_v4, output [15:0] o_u4, output [15:0] o_v5, output [15:0] o_v6, output [15:0] o_v7, output [15:0] o_v8, output [15:0] o_v9);
 function [15:0] f(input [15:0] p, q); integer j; begin f = 0; for (j=0;j<16;j=j+1) f[j] = p[j] & q[15-j];  end endfunction
 reg [15:0] tk; task tt(input [15:0] p, output [15:0] o); begin o = p ^ 3; if (p[1]) o = o + 1; end endtask
 reg [15:0] v1, u1; always @(posedge clk) begin u1 = {a[7:0], a[15:8]}; if ((f({a[0],b[15:1]}, b) == b)) u1 = u1 + ({a[0],b[15:1]} >> 1); v1 <= u1 ^ v1; end
 reg [15:0] v2; always @(negedge clk or negedge rn) if (!rn) v2 <= 8; else begin v2 <= ((9 | a) ^ (a - v1)); if (t) v2[n] <= s; end
 reg [15:0] v3; always @* begin tt(v2, v3); if (v2[0]) tt(v3, v3); end
 reg [15:0] v4, u4; always @(posedge clk) v4 <= {b[7:0], b[15:8]}; always @(posedge clk) u4 <= {b[7:0], b[15:8]};
 wire [15:0] v5; assign v5[7:0] = (f(v3, v2) << n); assign v5[15:8] = ((v1 + v1) ^ f(v4, v1));
 reg [15:0] v6; always_latch if (v4[8]) v6 = ({a[0],b[15:1]} ^ v2);
 reg [15:0] v7; always @* begin tt((~{a[0],b[15:1]}), v7); if (v2[0]) tt(v7, v7); end
 reg [15:0] v8, u8; always @(posedge clk) begin u8 = ((v2 + 5) | (v4 - v2)); if (((v4 - b) == v4)) u8 = u8 + (v6 % 3); v8 <= u8 & v8; end
 wire [15:0] v9; assign v9[7:0] = 19; assign v9[15:8] = (a[0] ? (v6 + 16) : (~11));
 assign o_v1 = v1;
 assign o_v2 = v2;
 assign o_v3 = v3;
 assign o_v4 = v4;
 assign o_u4 = u4;
 assign o_v5 = v5;
 assign o_v6 = v6;
 assign o_v7 = v7;
 assign o_v8 = v8;
 assign o_v9 = v9;
endmodule
module subc_520000115 #(parameter W=8, K=0)(input clk, input [W-1:0] d, input e, output [W-1:0] q); generate if (K==0) assign q = e ? d : ~d; else if (K==1) begin reg [W-1:0] r; always @(posedge clk) if (e) r <= d; assign q = r; end else begin reg [W-1:0] r [0:K-1]; integer i; always @(posedge clk) begin r[0] <= d; for (i=1;i<K;i=i+1) r[i] <= r[i-1] + e; end assign q = r[K-1]; end endgenerate endmodule
