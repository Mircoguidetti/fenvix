//C clk=2,clk2=6@1
module c_520000077(input clk, clk2, rn, s, t, input [4:0] n, input [31:0] a, b, output [31:0] o_v1, output [31:0] o_v2, output [31:0] o_v3, output [31:0] o_v4, output [31:0] o_u4, output [31:0] o_v5);
 function [31:0] f(input [31:0] p, q); integer j; begin f = 0; for (j=0;j<32;j=j+1) f[j] = p[j] ^ q[31-j];  end endfunction
 reg [31:0] tk; task tt(input [31:0] p, output [31:0] o); begin o = p ^ 4; if (p[1]) o = o + 1; end endtask
 wire [31:0] v1; genvar g1; generate for (g1=0; g1<32; g1=g1+1) begin : G1 if (g1==0) assign v1[0] = ((b - b) == b); else assign v1[g1] = v1[g1-1] & a[g1] | b[g1]; end endgenerate
 reg [31:0] v2; always @* if (((b - v1) != {a[0],b[31:1]})) v2 = (~({a[0],b[31:1]} | b)); else if (v1[11]) v2 = ({a[0],b[31:1]} + v1);
 reg [31:0] v3; always @* if (s) v3 = f({a[15:0], a[31:16]}, (b - b)); else if (b[1]) v3 = f(a, {a[0],b[31:1]});
 reg [31:0] v4, u4; always @(posedge clk2) begin u4 = ((v1 >> n[1:0]) - (v2 << n));  v4 <= u4 + v4; end
 wire [31:0] v5; genvar g5; generate for (g5=0; g5<32; g5=g5+1) begin : G5 reg q; always @(posedge clk) q <= a[g5] ^ s; assign v5[g5] = q; end endgenerate
 assign o_v1 = v1;
 assign o_v2 = v2;
 assign o_v3 = v3;
 assign o_v4 = v4;
 assign o_u4 = u4;
 assign o_v5 = v5;
endmodule
module subc_520000077 #(parameter W=8, K=0)(input clk, input [W-1:0] d, input e, output [W-1:0] q); generate if (K==0) assign q = e ? d : ~d; else if (K==1) begin reg [W-1:0] r; always @(posedge clk) if (e) r <= d; assign q = r; end else begin reg [W-1:0] r [0:K-1]; integer i; always @(posedge clk) begin r[0] <= d; for (i=1;i<K;i=i+1) r[i] <= r[i-1] + e; end assign q = r[K-1]; end endgenerate endmodule
