//C clk=2,clk2=6@1
module c_520000072(input clk, clk2, rn, s, t, input [2:0] n, input [7:0] a, b, output [7:0] o_v1, output [7:0] o_v2, output [7:0] o_v3, output [7:0] o_v4, output [7:0] o_v5, output [7:0] o_v6, output [7:0] o_v7, output [7:0] o_v8, output [7:0] o_v9);
 function [7:0] f(input [7:0] p, q); integer j; begin f = 0; for (j=0;j<8;j=j+1) f[j] = p[j] & q[7-j]; f = f ^ (p >> 1); end endfunction
 reg [7:0] tk; task tt(input [7:0] p, output [7:0] o); begin o = p ^ 6; if (p[1]) o = o + 1; end endtask
 wire [7:0] v1; subc_520000072 #(.W(8),.K(1)) i1(.clk(clk), .d(({a[0],b[7:1]} - b)), .e(s), .q(v1));
 wire [7:0] v2; assign v2[3:0] = 8; assign v2[7:4] = {a[0],b[7:1]};
 reg [7:0] v3, u3; always @(posedge clk) begin u3 = ((a[0] ? {a[0],b[7:1]} : v1) + a);  v3 <= u3 + v3; end
 wire [7:0] v4; assign v4[3:0] = ((v2 - v1) ^ (b & a)); assign v4[7:4] = (v2 | f(v2, b));
 reg [7:0] m5 [0:3]; always @(posedge clk) if (a[0]) m5[n[1:0]] <= ((f(v2, v2) != v3) ? (15 | v3) : (b << 2)); wire [7:0] v5 = m5[b[1:0]];
 reg [7:0] v6; always @(posedge clk2 or negedge rn) if (!rn) v6 <= 2; else begin v6 <= v1; if (((v1 ^ v2) > a)) v6[n] <= (v3 != 0); end
 reg [7:0] v7; always_latch if (v2[1]) v7 = ({a[3:0], a[7:4]} + (v3 - v5));
 reg [7:0] v8; always @* begin v8 = ((v6[2] ? v2 : v7) | ((a == v4) ? v3 : v4)); if (((t ? 14 : 18) == a)) v8[3:0] = (v1 ^ a); v8[n] = (v4 < v7); end
 reg [7:0] v9, u9; always @(negedge clk) begin u9 = ((v7 - v7) ^ f(v2, v1)); if (((v8 % a) == v1)) u9 = u9 + 9; v9 <= u9 & v9; end
 assign o_v1 = v1;
 assign o_v2 = v2;
 assign o_v3 = v3;
 assign o_v4 = v4;
 assign o_v5 = v5;
 assign o_v6 = v6;
 assign o_v7 = v7;
 assign o_v8 = v8;
 assign o_v9 = v9;
endmodule
module subc_520000072 #(parameter W=8, K=0)(input clk, input [W-1:0] d, input e, output [W-1:0] q); generate if (K==0) assign q = e ? d : ~d; else if (K==1) begin reg [W-1:0] r; always @(posedge clk) if (e) r <= d; assign q = r; end else begin reg [W-1:0] r [0:K-1]; integer i; always @(posedge clk) begin r[0] <= d; for (i=1;i<K;i=i+1) r[i] <= r[i-1] + e; end assign q = r[K-1]; end endgenerate endmodule
