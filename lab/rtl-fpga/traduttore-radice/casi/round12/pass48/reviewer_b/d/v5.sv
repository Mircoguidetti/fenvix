// udp comb, gate arrays, repeat/disable, defparam, generate case, supply
primitive mx(o, s, a, b); output o; input s, a, b; table 0 1 ? : 1; 0 0 ? : 0; 1 ? 1 : 1; 1 ? 0 : 0; x 0 0 : 0; x 1 1 : 1; endtable endprimitive
module sh(d, s, q); parameter N=1, K="L"; input [15:0] d; input s; output [15:0] q; genvar i; generate case (K) "L": assign q = s ? d << N : d; "R": assign q = s ? d >> N : d; default: for (i=0;i<16;i=i+1) mx m(q[i], s, d[i], d[(i+N)%16]); endcase endgenerate endmodule
module t(input clk, input [15:0] d, input [3:0] s, output [15:0] l, r, ro, output reg [4:0] ld, output co, output [3:0] sm); wire [15:0] a[0:4], b[0:4], c[0:4]; assign a[0]=d, b[0]=d, c[0]=d; genvar g;
  generate for (g=0;g<4;g=g+1) begin : x sh #(.N(1<<g)) p(a[g], s[g], a[g+1]); sh #(1<<g, "R") q(b[g], s[g], b[g+1]); sh u(c[g], s[g], c[g+1]); defparam u.N = 1<<g, u.K = "O"; end endgenerate assign l=a[4], r=b[4], ro=c[4];
  integer k; always @(posedge clk) begin : lp ld <= 16; k = 0; repeat (16) begin if (d[15-k]) begin ld <= k; disable lp; end k = k+1; end end
  wire [4:0] cy; wire [3:0] p1, g1, t1; supply0 gnd; assign cy[0]=gnd; xor x1[3:0](p1, d[3:0], d[7:4]), x2[3:0](sm, p1, cy[3:0]); and a1[3:0](g1, d[3:0], d[7:4]), a2[3:0](t1, p1, cy[3:0]); or o1[3:0](cy[4:1], g1, t1); assign co = cy[4];
endmodule
