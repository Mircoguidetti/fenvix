//C clk=2,clk2=6@1
module c_520000020(input clk, clk2, rn, s, t, input [1:0] n, input [3:0] a, b, output [3:0] o_v1, output [3:0] o_u1, output [3:0] o_v2, output [3:0] o_v3, output [3:0] o_v4, output [3:0] o_v5);
 function [3:0] f(input [3:0] p, q); integer j; begin f = 0; for (j=0;j<4;j=j+1) f[j] = p[j] ^ q[3-j]; f = f ^ (p >> 1); end endfunction
 reg [3:0] tk; task tt(input [3:0] p, output [3:0] o); begin o = p ^ 1; if (p[1]) o = o + 1; end endtask
 wire [3:0] v1 = ((b ^ b) << 1); wire [3:0] u1 = ((b ^ b) << 1);
 reg [3:0] v2; always @* begin v2 = f((b ^ u1), u1); if (((v1 - 0) > b)) v2[1:0] = {a[1:0], b[3:2]}; v2[n] = (({a[0],b[3:1]} / a) != {a[0],b[3:1]}); end
 wire [3:0] v3; subc_520000020 #(.W(4),.K(0)) i3(.clk(clk2), .d((u1 ^ 8)), .e(a[0]), .q(v3));
 reg [3:0] v4; always @(posedge clk or negedge rn) if (!rn) v4 <= 6; else begin v4 <= (f(b, v2) ^ {a[0],b[3:1]}); if (v1[0]) v4[n] <= t; end
 reg [3:0] v5; always_latch if (a[0]) v5 = v2;
 assign o_v1 = v1;
 assign o_u1 = u1;
 assign o_v2 = v2;
 assign o_v3 = v3;
 assign o_v4 = v4;
 assign o_v5 = v5;
endmodule
module subc_520000020 #(parameter W=8, K=0)(input clk, input [W-1:0] d, input e, output [W-1:0] q); generate if (K==0) assign q = e ? d : ~d; else if (K==1) begin reg [W-1:0] r; always @(posedge clk) if (e) r <= d; assign q = r; end else begin reg [W-1:0] r [0:K-1]; integer i; always @(posedge clk) begin r[0] <= d; for (i=1;i<K;i=i+1) r[i] <= r[i-1] + e; end assign q = r[K-1]; end endgenerate endmodule
