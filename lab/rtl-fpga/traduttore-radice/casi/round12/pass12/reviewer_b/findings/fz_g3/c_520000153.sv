//C clk=2,clk2=6@1
module c_520000153(input clk, clk2, rn, s, t, input [2:0] n, input [7:0] a, b, output [7:0] o_v1, output [7:0] o_u1, output [7:0] o_v2, output [7:0] o_v3, output [7:0] o_u3, output [7:0] o_v4, output [7:0] o_v5, output [7:0] o_v6, output [7:0] o_v7, output [7:0] o_v8, output [7:0] o_v9);
 function [7:0] f(input [7:0] p, q); integer j; begin f = 0; for (j=0;j<8;j=j+1) f[j] = p[j] ^ q[7-j]; if (p[0]) f = f + q; end endfunction
 reg [7:0] tk; task tt(input [7:0] p, output [7:0] o); begin o = p ^ 0; if (p[1]) o = o + 1; end endtask
 reg [7:0] v1, u1; always @(posedge clk) begin u1 = (b | ({a[0],b[7:1]} & {a[0],b[7:1]})); if (a[0]) u1 = u1 + (7 - a); v1 <= u1 & v1; end
 reg [7:0] v2; always @(posedge clk or negedge rn) if (!rn) v2 <= 7; else begin v2 <= (8 >> n[1:0]); if (((~{a[0],b[7:1]}) > u1)) v2[n] <= v1[6]; end
 reg [7:0] v3, u3; always @(negedge clk) v3 <= ((v1[6] ? 1 : v1) | (a + u1)); always @(negedge clk) u3 <= ((v1[6] ? 1 : v1) | (a + u1));
 wire [7:0] v4; assign v4[3:0] = (v2 + (v1 + v3)); assign v4[7:4] = (((v3 & u1) == v1) ? {b[3:0], b[7:4]} : (a - b));
 reg [7:0] v5, u5; always @(negedge clk) begin u5 = ((10 & v1) | f(u1, b)); if (((((v2 ^ v1) > v3) ? v2 : {a[0],b[7:1]}) == v4)) u5 = u5 + (v1[6] ? u3 : v2); v5 <= u5 ^ v5; end
 reg [7:0] v6; always @* begin v6 = ((({a[0],b[7:1]} | v2) < v1) ? (v5 + a) : (8 + {a[0],b[7:1]})); if ((f(v4, v1) == u3)) v6[3:0] = (u3 - u3); v6[n] = ((v5 - v3) > v1); end
 wire [7:0] v7; subc_520000153 #(.W(8),.K(0)) i7(.clk(clk), .d({a[0],b[7:1]}), .e(v1[6]), .q(v7));
 reg [7:0] v8, u8; always @(negedge clk) begin u8 = (v2[5] ? 17 : {b[3:0], b[7:4]}); if (((v1 ^ a) > v3)) u8 = u8 + (~8); v8 <= u8 + v8; end
 wire [7:0] v9; genvar g9; generate for (g9=0; g9<8; g9=g9+1) begin : G9 if (g9==0) assign v9[0] = v3[6]; else assign v9[g9] = v9[g9-1] & a[g9] | b[g9]; end endgenerate
 assign o_v1 = v1;
 assign o_u1 = u1;
 assign o_v2 = v2;
 assign o_v3 = v3;
 assign o_u3 = u3;
 assign o_v4 = v4;
 assign o_v5 = v5;
 assign o_v6 = v6;
 assign o_v7 = v7;
 assign o_v8 = v8;
 assign o_v9 = v9;
endmodule
module subc_520000153 #(parameter W=8, K=0)(input clk, input [W-1:0] d, input e, output [W-1:0] q); generate if (K==0) assign q = e ? d : ~d; else if (K==1) begin reg [W-1:0] r; always @(posedge clk) if (e) r <= d; assign q = r; end else begin reg [W-1:0] r [0:K-1]; integer i; always @(posedge clk) begin r[0] <= d; for (i=1;i<K;i=i+1) r[i] <= r[i-1] + e; end assign q = r[K-1]; end endgenerate endmodule
