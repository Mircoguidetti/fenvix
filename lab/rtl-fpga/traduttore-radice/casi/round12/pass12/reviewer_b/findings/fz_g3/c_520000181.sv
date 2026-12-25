//C clk=2,clk2=6@1
module c_520000181(input clk, clk2, rn, s, t, input [1:0] n, input [3:0] a, b, output [3:0] o_v1, output [3:0] o_v2, output [3:0] o_u2, output [3:0] o_v3, output [3:0] o_u3, output [3:0] o_v4, output [3:0] o_v5, output [3:0] o_v6, output [3:0] o_u6, output [3:0] o_v7);
 function [3:0] f(input [3:0] p, q); integer j; begin f = 0; for (j=0;j<4;j=j+1) f[j] = p[j] | q[3-j]; f = f ^ (p >> 1); end endfunction
 reg [3:0] tk; task tt(input [3:0] p, output [3:0] o); begin o = p ^ 3; if (p[1]) o = o + 1; end endtask
 wire [3:0] v1; assign v1[1:0] = ((~b) ^ {b[1:0], b[3:2]}); assign v1[3:2] = 15;
 reg [3:0] v2, u2; always @(posedge clk) begin u2 = f(({a[0],b[3:1]} ^ b), (b ^ v1)); if (((v1 >> 2) > {a[0],b[3:1]})) u2 = u2 + f(a, 15); v2 <= u2 & v2; end
 reg [3:0] v3, u3; always @(posedge clk) v3 <= ((~4) & (v1 | {a[0],b[3:1]})); always @(posedge clk) u3 <= ((~4) & (v1 | {a[0],b[3:1]}));
 reg [3:0] v4; always @(posedge clk2 or negedge rn) if (!rn) v4 <= 5; else begin v4 <= ((a | u2) & f(15, v2)); if (b[1]) v4[n] <= a[0]; end
 reg [3:0] v5; always @* if (({a[1:0], a[3:2]} != v2)) v5 = ((v2 - v1) / a); else if ((u3 != b)) v5 = v4;
 reg [3:0] v6, u6; always @(posedge clk2) begin u6 = ((v3 ^ u3) ^ (~v1));  v6 <= u6 + v6; end
 wire [3:0] v7; subc_520000181 #(.W(4),.K(1)) i7(.clk(clk), .d((v5 - v3)), .e(b[1]), .q(v7));
 assign o_v1 = v1;
 assign o_v2 = v2;
 assign o_u2 = u2;
 assign o_v3 = v3;
 assign o_u3 = u3;
 assign o_v4 = v4;
 assign o_v5 = v5;
 assign o_v6 = v6;
 assign o_u6 = u6;
 assign o_v7 = v7;
endmodule
module subc_520000181 #(parameter W=8, K=0)(input clk, input [W-1:0] d, input e, output [W-1:0] q); generate if (K==0) assign q = e ? d : ~d; else if (K==1) begin reg [W-1:0] r; always @(posedge clk) if (e) r <= d; assign q = r; end else begin reg [W-1:0] r [0:K-1]; integer i; always @(posedge clk) begin r[0] <= d; for (i=1;i<K;i=i+1) r[i] <= r[i-1] + e; end assign q = r[K-1]; end endgenerate endmodule
