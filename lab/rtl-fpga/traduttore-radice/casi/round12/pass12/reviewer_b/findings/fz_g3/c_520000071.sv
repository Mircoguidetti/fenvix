//C clk=2,clk2=6@1
module c_520000071(input clk, clk2, rn, s, t, input [2:0] n, input [7:0] a, b, output [7:0] o_v1, output [7:0] o_u1, output [7:0] o_v2, output [7:0] o_v3, output [7:0] o_u3, output [7:0] o_v4, output [7:0] o_v5, output [7:0] o_v6, output [7:0] o_v7, output [7:0] o_u7, output [7:0] o_v8, output [7:0] o_u8);
 function [7:0] f(input [7:0] p, q); integer j; begin f = 0; for (j=0;j<8;j=j+1) f[j] = p[j] | q[7-j]; if (p[0]) f = f + q; end endfunction
 reg [7:0] tk; task tt(input [7:0] p, output [7:0] o); begin o = p ^ 1; if (p[1]) o = o + 1; end endtask
 reg [7:0] v1, u1; always @(posedge clk2) v1 <= {b[3:0], b[7:4]}; always @(posedge clk2) u1 <= {b[3:0], b[7:4]};
 reg [7:0] v2; always_latch if (v1[0]) v2 = ((u1 + u1) | f(1, a));
 reg [7:0] v3, u3; always @(posedge clk) v3 <= (({a[0],b[7:1]} - v2) ^ v1); always @(posedge clk) u3 <= (({a[0],b[7:1]} - v2) ^ v1);
 reg [7:0] m4 [0:3]; always @(posedge clk2) if ((f(u1, u1) > v3)) m4[n[1:0]] <= ((v3 & u1) + (v3[5] ? v1 : 16)); wire [7:0] v4 = m4[b[1:0]];
 wire [7:0] v5; assign v5[3:0] = ((v4 - u1) | v4); assign v5[7:4] = ({b[3:0], b[7:4]} << n);
 wire [7:0] v6; assign v6[3:0] = (((v4 == u3) ? u1 : v5) / a); assign v6[7:4] = ((v3 ^ u3) / a);
 wire [7:0] v7 = ((v1 + u3) / a); wire [7:0] u7 = ((v1 + u3) / a);
 wire [7:0] v8 = v4; wire [7:0] u8 = v4;
 assign o_v1 = v1;
 assign o_u1 = u1;
 assign o_v2 = v2;
 assign o_v3 = v3;
 assign o_u3 = u3;
 assign o_v4 = v4;
 assign o_v5 = v5;
 assign o_v6 = v6;
 assign o_v7 = v7;
 assign o_u7 = u7;
 assign o_v8 = v8;
 assign o_u8 = u8;
endmodule
module subc_520000071 #(parameter W=8, K=0)(input clk, input [W-1:0] d, input e, output [W-1:0] q); generate if (K==0) assign q = e ? d : ~d; else if (K==1) begin reg [W-1:0] r; always @(posedge clk) if (e) r <= d; assign q = r; end else begin reg [W-1:0] r [0:K-1]; integer i; always @(posedge clk) begin r[0] <= d; for (i=1;i<K;i=i+1) r[i] <= r[i-1] + e; end assign q = r[K-1]; end endgenerate endmodule
