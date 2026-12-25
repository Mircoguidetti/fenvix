//C clk=2,clk2=6@1
module c_520000097(input clk, clk2, rn, s, t, input [3:0] n, input [15:0] a, b, output [15:0] o_v1, output [15:0] o_v2, output [15:0] o_v3, output [15:0] o_v4, output [15:0] o_v5, output [15:0] o_v6, output [15:0] o_v7, output [15:0] o_u7);
 function [15:0] f(input [15:0] p, q); integer j; begin f = 0; for (j=0;j<16;j=j+1) f[j] = p[j] ^ q[15-j];  end endfunction
 reg [15:0] tk; task tt(input [15:0] p, output [15:0] o); begin o = p ^ 0; if (p[1]) o = o + 1; end endtask
 reg [15:0] v1; always_latch if (a[0]) v1 = ((b + b) + ({a[0],b[15:1]} & a));
 wire [15:0] v2; assign v2[7:0] = v1; assign v2[15:8] = ((v1 - v1) | ({a[0],b[15:1]} ^ {a[0],b[15:1]}));
 wire [15:0] v3; subc_520000097 #(.W(16),.K(1)) i3(.clk(clk), .d((b >> 1)), .e(v1[2]), .q(v3));
 reg [15:0] v4; always_latch if (t) v4 = v1;
 reg [15:0] v5; always @(posedge clk2 or negedge rn) if (!rn) v5 <= 2; else begin v5 <= ((v3 >> 2) >> n); if (((v4 - b) < v1)) v5[n] <= ((3 - v3) < v1); end
 reg [15:0] m6 [0:3]; always @(negedge clk) if (a[0]) m6[n[1:0]] <= (7 & (a[0] ? v2 : v5)); wire [15:0] v6 = m6[b[1:0]];
 reg [15:0] v7, u7; always @(negedge clk) v7 <= f((a | 10), (v1 / a)); always @(negedge clk) u7 <= f((a | 10), (v1 / a));
 assign o_v1 = v1;
 assign o_v2 = v2;
 assign o_v3 = v3;
 assign o_v4 = v4;
 assign o_v5 = v5;
 assign o_v6 = v6;
 assign o_v7 = v7;
 assign o_u7 = u7;
endmodule
module subc_520000097 #(parameter W=8, K=0)(input clk, input [W-1:0] d, input e, output [W-1:0] q); generate if (K==0) assign q = e ? d : ~d; else if (K==1) begin reg [W-1:0] r; always @(posedge clk) if (e) r <= d; assign q = r; end else begin reg [W-1:0] r [0:K-1]; integer i; always @(posedge clk) begin r[0] <= d; for (i=1;i<K;i=i+1) r[i] <= r[i-1] + e; end assign q = r[K-1]; end endgenerate endmodule
