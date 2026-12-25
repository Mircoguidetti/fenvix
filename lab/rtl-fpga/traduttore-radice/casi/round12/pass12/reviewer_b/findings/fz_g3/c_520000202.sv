//C clk=2,clk2=6@1
module c_520000202(input clk, clk2, rn, s, t, input [2:0] n, input [7:0] a, b, output [7:0] o_v1, output [7:0] o_v2, output [7:0] o_v3, output [7:0] o_v4, output [7:0] o_v5, output [7:0] o_v6, output [7:0] o_v7);
 function [7:0] f(input [7:0] p, q); integer j; begin f = 0; for (j=0;j<8;j=j+1) f[j] = p[j] ^ q[7-j]; f = f ^ (p >> 1); end endfunction
 reg [7:0] tk; task tt(input [7:0] p, output [7:0] o); begin o = p ^ 5; if (p[1]) o = o + 1; end endtask
 wire [7:0] v1; assign v1[3:0] = f((16 << 1), ({a[0],b[7:1]} >> n)); assign v1[7:4] = b;
 reg [7:0] v2; always @(posedge clk or negedge rn) if (!rn) v2 <= 0; else begin v2 <= {b[3:0], a[7:4]}; if (((v1 | 8) == v1)) v2[n] <= t; end
 wire [7:0] v3; assign v3[3:0] = (v2 & (v2 / 3)); assign v3[7:4] = (v1 - v1);
 reg [7:0] v4; always @* begin tt(v1, v4); if (v2[1]) tt(v4, v4); end
 reg [7:0] v5; always @(negedge clk or negedge rn) if (!rn) v5 <= 6; else begin v5 <= ((v2 | v1) | (a + 1)); if (t) v5[n] <= (f(v2, v1) == 14); end
 reg [7:0] v6; always_latch if (a[0]) v6 = (v2[1] ? (v3[1] ? v1 : v3) : {a[0],b[7:1]});
 wire [7:0] v7; assign v7[3:0] = {a[3:0], a[7:4]}; assign v7[7:4] = f((v4 + v2), (v4 | v4));
 assign o_v1 = v1;
 assign o_v2 = v2;
 assign o_v3 = v3;
 assign o_v4 = v4;
 assign o_v5 = v5;
 assign o_v6 = v6;
 assign o_v7 = v7;
endmodule
module subc_520000202 #(parameter W=8, K=0)(input clk, input [W-1:0] d, input e, output [W-1:0] q); generate if (K==0) assign q = e ? d : ~d; else if (K==1) begin reg [W-1:0] r; always @(posedge clk) if (e) r <= d; assign q = r; end else begin reg [W-1:0] r [0:K-1]; integer i; always @(posedge clk) begin r[0] <= d; for (i=1;i<K;i=i+1) r[i] <= r[i-1] + e; end assign q = r[K-1]; end endgenerate endmodule
