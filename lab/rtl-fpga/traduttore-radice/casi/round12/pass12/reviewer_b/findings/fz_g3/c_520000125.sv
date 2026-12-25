//C clk=2,clk2=6@1
module c_520000125(input clk, clk2, rn, s, t, input [4:0] n, input [31:0] a, b, output [31:0] o_v1, output [31:0] o_v2, output [31:0] o_v3, output [31:0] o_v4, output [31:0] o_v5, output [31:0] o_u5, output [31:0] o_v6, output [31:0] o_u6, output [31:0] o_v7, output [31:0] o_u7, output [31:0] o_v8, output [31:0] o_u8);
 function [31:0] f(input [31:0] p, q); integer j; begin f = 0; for (j=0;j<32;j=j+1) f[j] = p[j] ^ q[31-j]; if (p[0]) f = f + q; end endfunction
 reg [31:0] tk; task tt(input [31:0] p, output [31:0] o); begin o = p ^ 5; if (p[1]) o = o + 1; end endtask
 wire [31:0] v1; subc_520000125 #(.W(32),.K(0)) i1(.clk(clk), .d((a[0] ? {a[0],b[31:1]} : a)), .e(b[1]), .q(v1));
 reg [31:0] v2; always @* begin v2 = ((((a & v1) < v1) ? a : v1) % b); if (((19 | b) < b)) v2[15:0] = (7 - {a[0],b[31:1]}); v2[n] = (b > v1); end
 reg [31:0] v3; always @* begin v3 = (v1[16] ? (1 ^ {a[0],b[31:1]}) : (v2 + a)); if ((({a[0],b[31:1]} + a) < {a[0],b[31:1]})) v3[15:0] = f(a, v2); v3[n] = a[0]; end
 wire [31:0] v4; assign v4[15:0] = v3; assign v4[31:16] = ((v2 + a) & (b + 11));
 wire [31:0] v5 = (v3[31] ? ({a[0],b[31:1]} & v2) : (v4 | v2)); wire [31:0] u5 = (v3[31] ? ({a[0],b[31:1]} & v2) : (v4 | v2));
 reg [31:0] v6, u6; always @(posedge clk) begin u6 = (u5 % a);  v6 <= u6 & v6; end
 reg [31:0] v7, u7; always @(posedge clk2) begin u7 = (f(v1, a) ^ {a[15:0], a[31:16]}); if (a[0]) u7 = u7 + (v4 - 3); v7 <= u7 + v7; end
 wire [31:0] v8 = f(u6, (a - u6)); wire [31:0] u8 = f(u6, (a - u6));
 assign o_v1 = v1;
 assign o_v2 = v2;
 assign o_v3 = v3;
 assign o_v4 = v4;
 assign o_v5 = v5;
 assign o_u5 = u5;
 assign o_v6 = v6;
 assign o_u6 = u6;
 assign o_v7 = v7;
 assign o_u7 = u7;
 assign o_v8 = v8;
 assign o_u8 = u8;
endmodule
module subc_520000125 #(parameter W=8, K=0)(input clk, input [W-1:0] d, input e, output [W-1:0] q); generate if (K==0) assign q = e ? d : ~d; else if (K==1) begin reg [W-1:0] r; always @(posedge clk) if (e) r <= d; assign q = r; end else begin reg [W-1:0] r [0:K-1]; integer i; always @(posedge clk) begin r[0] <= d; for (i=1;i<K;i=i+1) r[i] <= r[i-1] + e; end assign q = r[K-1]; end endgenerate endmodule
