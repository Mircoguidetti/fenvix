module ln148(input clk, input rst, input [15:0] a, input [31:0] ad, input signed [7:0] s, input [4:0] i, input [2:0] n, input c, input [7:0] d, output logic [31:0] y, output logic [7:0] q);
 logic [23:0][1:0] v;
 always_comb begin for (int k = 0; k < 22; k++) v[k] = d[3:0] >> (k%3); if (a[8]) begin if ((c || n[0]) && ({n,c,n} >= 0 && {n,c,n} < 22)) v[{n,c,n}] = d; end if (!((i ^ 3 == 0 || i ^ 3 == 21))) ; else v[i ^ 3] = d ^ a[7:0]; end
 always_comb begin for (int k = 22; k < 24; k++) v[k] = d[3:0] >> (k%3); if (a[5]) begin if (i + 1 >= 22 && i + 1 < 24) v[i + 1] = q; end if (a[13]) begin if ((i + 1) - 22 < 2 && (i + 1) >= 22) v[i + 1] = d ^ a[7:0]; end end
 always_comb begin y = 0; for (int k = 0; k < 24; k++) y = {y[28:0], y[31:29]} ^ 32'(v[k]); end
 always @(posedge clk) q <= v[a % 24];
endmodule
