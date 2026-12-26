module ln141(input clk, input rst, input [15:0] a, input [31:0] ad, input signed [7:0] s, input [4:0] i, input [2:0] n, input c, input [7:0] d, output logic [31:0] y, output logic [7:0] q);
 logic [15:0] v;
 always_comb begin for (int k = 0; k < 3; k++) v[k] = d[k%8]; if (a[11]) begin if ((i ^ 3) - 0 < 3 && (i ^ 3) >= 0) v[i ^ 3] = q; end end
 always_comb begin for (int k = 3; k < 10; k++) v[k] = d[k%8]; if (a[7]) begin if ((i * 2 == 3 || i * 2 == 9)) v[i * 2] = q; end end
 always_comb begin for (int k = 10; k < 16; k++) v[k] = d[k%8]; if (!((c || n[0]) && ({i[4],i} >= 10 && {i[4],i} < 16))) ; else v[{i[4],i}] = q; if (a[1]) begin if (({c,n}) - 10 < 6 && ({c,n}) >= 10) v[{c,n}] = q; end end
 always_comb begin y = 0; for (int k = 0; k < 16; k++) y = {y[28:0], y[31:29]} ^ 32'(v[k]); end
 always @(posedge clk) q <= v[a % 16];
endmodule
