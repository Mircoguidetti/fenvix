//C clk=2,clk2=6@1
module c_520000028(input clk, clk2, rn, s, t, input [2:0] n, input [7:0] a, b, output [7:0] o_v1, output [7:0] o_v2, output [7:0] o_v3, output [7:0] o_v4, output [7:0] o_v5);
 function [7:0] f(input [7:0] p, q); integer j; begin f = 0; for (j=0;j<8;j=j+1) f[j] = p[j] ^ q[7-j];  end endfunction
 reg [7:0] tk; task tt(input [7:0] p, output [7:0] o); begin o = p ^ 3; if (p[1]) o = o + 1; end endtask
 reg [7:0] v1; always @* if (a[0]) v1 = (({a[0],b[7:1]} | {a[0],b[7:1]}) + (a << n[1:0])); else if (a[0]) v1 = ((f({a[0],b[7:1]}, 7) != b) ? {a[0],b[7:1]} : a);
 wire [7:0] v2; subc_520000028 #(.W(8),.K(3)) i2(.clk(clk2), .d(f(3, a)), .e(v1[0]), .q(v2));
 reg [7:0] v3; always @* if (a[0]) v3 = v1; else if (b[1]) v3 = (6 + a);
 reg [7:0] v4; always @* begin tt(f(b, v2), v4); if (v1[0]) tt(v4, v4); end
 wire [7:0] v5; genvar g5; generate for (g5=0; g5<8; g5=g5+1) begin : G5 if (g5==0) assign v5[0] = v1[0]; else assign v5[g5] = v5[g5-1] & a[g5] | b[g5]; end endgenerate
 assign o_v1 = v1;
 assign o_v2 = v2;
 assign o_v3 = v3;
 assign o_v4 = v4;
 assign o_v5 = v5;
endmodule
module subc_520000028 #(parameter W=8, K=0)(input clk, input [W-1:0] d, input e, output [W-1:0] q); generate if (K==0) assign q = e ? d : ~d; else if (K==1) begin reg [W-1:0] r; always @(posedge clk) if (e) r <= d; assign q = r; end else begin reg [W-1:0] r [0:K-1]; integer i; always @(posedge clk) begin r[0] <= d; for (i=1;i<K;i=i+1) r[i] <= r[i-1] + e; end assign q = r[K-1]; end endgenerate endmodule
