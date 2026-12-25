//C clk=2,clk2=6@1
module c_520000079(input clk, clk2, rn, s, t, input [4:0] n, input [39:0] a, b, output [39:0] o_v1, output [39:0] o_v2, output [39:0] o_v3, output [39:0] o_u3, output [39:0] o_v4, output [39:0] o_v5, output [39:0] o_u5, output [39:0] o_v6, output [39:0] o_v7);
 function [39:0] f(input [39:0] p, q); integer j; begin f = 0; for (j=0;j<40;j=j+1) f[j] = p[j] | q[39-j];  end endfunction
 reg [39:0] tk; task tt(input [39:0] p, output [39:0] o); begin o = p ^ 1; if (p[1]) o = o + 1; end endtask
 wire [39:0] v1; assign v1[19:0] = f(a, ({a[0],b[39:1]} ^ {a[0],b[39:1]})); assign v1[39:20] = f((b & {a[0],b[39:1]}), (((a & 5) != {a[0],b[39:1]}) ? {a[0],b[39:1]} : a));
 wire [39:0] v2; genvar g2; generate for (g2=0; g2<40; g2=g2+1) begin : G2 if (g2==0) assign v2[0] = s; else assign v2[g2] = v2[g2-1] & a[g2] | b[g2]; end endgenerate
 wire [39:0] v3 = ({a[0],b[39:1]} - {a[0],b[39:1]}); wire [39:0] u3 = ({a[0],b[39:1]} - {a[0],b[39:1]});
 reg [39:0] v4; always_latch if (v1[24]) v4 = a;
 reg [39:0] v5, u5; always @(negedge clk) v5 <= (~f(v4, v4)); always @(negedge clk) u5 <= (~f(v4, v4));
 wire [39:0] v6; assign v6[19:0] = b; assign v6[39:20] = f((v2[17] ? v5 : v4), (((b << 1) > v2) ? b : b));
 reg [39:0] v7; always @(negedge clk or negedge rn) if (!rn) v7 <= 0; else begin v7 <= ((u5 | u5) ^ u3); if ((a < v3)) v7[n] <= ((v1 - v5) < b); end
 assign o_v1 = v1;
 assign o_v2 = v2;
 assign o_v3 = v3;
 assign o_u3 = u3;
 assign o_v4 = v4;
 assign o_v5 = v5;
 assign o_u5 = u5;
 assign o_v6 = v6;
 assign o_v7 = v7;
endmodule
module subc_520000079 #(parameter W=8, K=0)(input clk, input [W-1:0] d, input e, output [W-1:0] q); generate if (K==0) assign q = e ? d : ~d; else if (K==1) begin reg [W-1:0] r; always @(posedge clk) if (e) r <= d; assign q = r; end else begin reg [W-1:0] r [0:K-1]; integer i; always @(posedge clk) begin r[0] <= d; for (i=1;i<K;i=i+1) r[i] <= r[i-1] + e; end assign q = r[K-1]; end endgenerate endmodule
